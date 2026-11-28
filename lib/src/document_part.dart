import 'dart:convert';
import 'dart:typed_data';

import 'package:checked_json/checked_json.dart';

import 'document_part_handle.dart';
import 'image_media_type.dart';
import 'recorded_time.dart';

/// One part of a document whose content its text does not hold, as read
/// back by its [handle]. Each kind is its own case and takes only its own
/// kind of handle, so a comment cannot carry an image's handle.
sealed class DocumentPart {
  const DocumentPart();

  /// [json] as a [DocumentPart], read strictly: its `handle` says which
  /// case it is, and a field missing, extra or of the wrong type is a
  /// [FormatException].
  factory DocumentPart.fromJson(JsonObject json) {
    final handle =
        DocumentPartHandle.parse(json.string('handle')) ??
        (throw JsonFieldException('handle', 'a document part handle'));
    return switch (handle) {
      CommentHandle() => CommentPart._fromJson(handle, json),
      InsertionHandle() => InsertionPart._fromJson(handle, json),
      DeletionHandle() => DeletionPart._fromJson(handle, json),
      EquationHandle() => EquationPart._fromJson(handle, json),
      ImageHandle() => ImagePart._fromJson(handle, json),
      ChartHandle() => ChartPart._fromJson(handle, json),
    };
  }

  DocumentPartHandle<DocumentPart> get handle;

  /// This part as JSON, which [DocumentPart.fromJson] reads back.
  JsonObject toJson();
}

/// A comment. A reply is a comment of its own, with its own handle, and
/// names the comment it answers in [inReplyTo].
final class CommentPart extends DocumentPart {
  const CommentPart({
    required this.handle,
    required this.author,
    this.initials,
    this.date,
    required this.text,
    this.anchoredText,
    this.inReplyTo,
    this.resolved = false,
  });

  factory CommentPart._fromJson(CommentHandle handle, JsonObject json) {
    _onlyFields(json, const {
      'handle',
      'author',
      'initials',
      'date',
      'text',
      'anchoredText',
      'inReplyTo',
      'resolved',
    }, 'a comment');
    final inReplyTo = json.stringOrNull('inReplyTo');
    return CommentPart(
      handle: handle,
      author: json.string('author'),
      initials: json.stringOrNull('initials'),
      date: _dateOrNull(json),
      text: json.string('text'),
      anchoredText: json.stringOrNull('anchoredText'),
      inReplyTo: inReplyTo == null
          ? null
          : switch (DocumentPartHandle.parse(inReplyTo)) {
              final CommentHandle comment => comment,
              null ||
              InsertionHandle() ||
              DeletionHandle() ||
              EquationHandle() ||
              ImageHandle() ||
              ChartHandle() => throw JsonFieldException(
                'inReplyTo',
                'a comment handle',
              ),
            },
      resolved: json.boolean('resolved'),
    );
  }

  @override
  final CommentHandle handle;

  final String author;
  final String? initials;

  /// Null when the document records none.
  final RecordedTime? date;

  /// The comment's own words, which may be empty.
  final String text;

  /// The document's text the comment is anchored to, which may run across
  /// paragraphs and include deleted text. Null for a comment on a point.
  final String? anchoredText;

  /// The comment this one replies to; null for one that starts a thread.
  final CommentHandle? inReplyTo;

  /// Marked done in Word.
  final bool resolved;

  @override
  JsonObject toJson() => JsonObject.of({
    'handle': handle.toJson(),
    'author': author,
    'initials': ?initials,
    'date': ?date?.toJson(),
    'text': text,
    'anchoredText': ?anchoredText,
    'inReplyTo': ?inReplyTo?.toJson(),
    'resolved': resolved,
  });
}

/// Text a tracked change put into the document.
final class InsertionPart extends DocumentPart {
  const InsertionPart({
    required this.handle,
    required this.author,
    this.date,
    required this.text,
  });

  factory InsertionPart._fromJson(InsertionHandle handle, JsonObject json) {
    _onlyFields(json, _trackedChangeFields, 'an insertion');
    return InsertionPart(
      handle: handle,
      author: json.string('author'),
      date: _dateOrNull(json),
      text: json.string('text'),
    );
  }

  @override
  final InsertionHandle handle;

  final String author;

  /// Null when the document records none.
  final RecordedTime? date;

  /// The text inserted, now in the document. Empty when what was inserted
  /// is not text, such as an image.
  final String text;

  @override
  JsonObject toJson() => _trackedChangeJson(handle, author, date, text);
}

/// Text a tracked change took out of the document.
final class DeletionPart extends DocumentPart {
  const DeletionPart({
    required this.handle,
    required this.author,
    this.date,
    required this.text,
  });

  factory DeletionPart._fromJson(DeletionHandle handle, JsonObject json) {
    _onlyFields(json, _trackedChangeFields, 'a deletion');
    return DeletionPart(
      handle: handle,
      author: json.string('author'),
      date: _dateOrNull(json),
      text: json.string('text'),
    );
  }

  @override
  final DeletionHandle handle;

  final String author;

  /// Null when the document records none.
  final RecordedTime? date;

  /// The text deleted, no longer in the document. Empty when what was
  /// deleted is not text.
  final String text;

  @override
  JsonObject toJson() => _trackedChangeJson(handle, author, date, text);
}

/// An equation, as the document stores it.
final class EquationPart extends DocumentPart {
  const EquationPart({required this.handle, required this.omml});

  factory EquationPart._fromJson(EquationHandle handle, JsonObject json) {
    _onlyFields(json, const {'handle', 'omml'}, 'an equation');
    return EquationPart(handle: handle, omml: json.string('omml'));
  }

  @override
  final EquationHandle handle;

  /// The `m:oMath` element as stored, in Office Math Markup.
  final String omml;

  @override
  JsonObject toJson() =>
      JsonObject.of({'handle': handle.toJson(), 'omml': omml});
}

/// An image: its bytes are in the document, or it links to them outside.
sealed class ImagePart extends DocumentPart {
  const ImagePart({required this.handle, this.altText, this.title});

  factory ImagePart._fromJson(ImageHandle handle, JsonObject json) =>
      switch (json.string('stored')) {
        'embedded' => EmbeddedImagePart._fromJson(handle, json),
        'linked' => LinkedImagePart._fromJson(handle, json),
        final stored => throw FormatException(
          '`stored` is not embedded or linked: $stored',
        ),
      };

  @override
  final ImageHandle handle;

  /// The description a reader of the document is given in its place.
  final String? altText;

  final String? title;
}

/// An image whose bytes are in the document.
final class EmbeddedImagePart extends ImagePart {
  const EmbeddedImagePart({
    required super.handle,
    required this.mediaType,
    required this.bytes,
    super.altText,
    super.title,
  });

  factory EmbeddedImagePart._fromJson(ImageHandle handle, JsonObject json) {
    _onlyFields(json, const {
      'handle',
      'stored',
      'mediaType',
      'bytes',
      'altText',
      'title',
    }, 'an embedded image');
    return EmbeddedImagePart(
      handle: handle,
      mediaType:
          ImageMediaType.parse(json.string('mediaType')) ??
          (throw JsonFieldException('mediaType', 'a media type')),
      bytes: _base64(json, 'bytes'),
      altText: json.stringOrNull('altText'),
      title: json.stringOrNull('title'),
    );
  }

  final ImageMediaType mediaType;

  /// The image as stored, unconverted.
  final Uint8List bytes;

  @override
  JsonObject toJson() => JsonObject.of({
    'handle': handle.toJson(),
    'stored': 'embedded',
    'mediaType': mediaType.toJson(),
    'bytes': base64Encode(bytes),
    'altText': ?altText,
    'title': ?title,
  });
}

/// An image the document links to rather than holds, so it has no bytes.
final class LinkedImagePart extends ImagePart {
  const LinkedImagePart({
    required super.handle,
    required this.target,
    super.altText,
    super.title,
  });

  factory LinkedImagePart._fromJson(ImageHandle handle, JsonObject json) {
    _onlyFields(json, const {
      'handle',
      'stored',
      'target',
      'altText',
      'title',
    }, 'a linked image');
    return LinkedImagePart(
      handle: handle,
      target:
          Uri.tryParse(json.string('target')) ??
          (throw JsonFieldException('target', 'a URI')),
      altText: json.stringOrNull('altText'),
      title: json.stringOrNull('title'),
    );
  }

  /// Where the image's bytes are.
  final Uri target;

  @override
  JsonObject toJson() => JsonObject.of({
    'handle': handle.toJson(),
    'stored': 'linked',
    'target': target.toString(),
    'altText': ?altText,
    'title': ?title,
  });
}

/// A chart, as its part's XML: its type, title, and the cached copies of
/// its series names, categories and values.
final class ChartPart extends DocumentPart {
  const ChartPart({required this.handle, required this.chartXml});

  factory ChartPart._fromJson(ChartHandle handle, JsonObject json) {
    _onlyFields(json, const {'handle', 'chartXml'}, 'a chart');
    return ChartPart(handle: handle, chartXml: json.string('chartXml'));
  }

  @override
  final ChartHandle handle;

  /// The chart part (`word/charts/chartN.xml`) as stored.
  final String chartXml;

  @override
  JsonObject toJson() =>
      JsonObject.of({'handle': handle.toJson(), 'chartXml': chartXml});
}

const _trackedChangeFields = {'handle', 'author', 'date', 'text'};

JsonObject _trackedChangeJson(
  DocumentPartHandle<DocumentPart> handle,
  String author,
  RecordedTime? date,
  String text,
) => JsonObject.of({
  'handle': handle.toJson(),
  'author': author,
  'date': ?date?.toJson(),
  'text': text,
});

void _onlyFields(JsonObject json, Set<String> fields, String what) {
  for (final key in json.keys) {
    if (!fields.contains(key)) {
      throw FormatException('`$key` is not a field of $what');
    }
  }
}

RecordedTime? _dateOrNull(JsonObject json) {
  final date = json.stringOrNull('date');
  if (date == null) return null;
  return RecordedTime.parse(date) ??
      (throw JsonFieldException('date', 'an ISO 8601 time'));
}

Uint8List _base64(JsonObject json, String field) {
  try {
    return base64Decode(json.string(field));
  } on JsonFieldException {
    rethrow;
  } on FormatException {
    throw JsonFieldException(field, 'base64');
  }
}
