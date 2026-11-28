import 'dart:typed_data';

import 'package:is_outcome_vocabulary/is_outcome_vocabulary.dart';

import 'document_part.dart';

/// A kind of document part whose content the document's text does not
/// hold, so the text leaves a hole naming it by a [DocumentPartHandle].
enum DocumentPartKind {
  comment('c'),
  insertion('i'),
  deletion('d'),
  equation('eq'),
  image('im'),
  chart('ch');

  const DocumentPartKind(this.prefix);

  /// The letters a handle of this kind starts with. Two prefixes may share a
  /// first letter (`c` and `ch`); a digit always follows the prefix, so a
  /// whole handle still has one reading.
  final String prefix;
}

/// The handle of one document part, such as `c1` or `im2`: its [kind], and
/// its [number] among the parts of that kind, counted from 1 in reading
/// order. [P] is the part it names, so reading a [CommentHandle] gives a
/// [CommentPart].
///
/// Made only by counting, [first] then [next], so a number below 1 cannot
/// be built. [parse] reads one back from text.
sealed class DocumentPartHandle<P extends DocumentPart> {
  const DocumentPartHandle._(this.number);

  /// The first part of [kind] in reading order: `c1` for a comment.
  static DocumentPartHandle<DocumentPart> first(DocumentPartKind kind) =>
      switch (kind) {
        DocumentPartKind.comment => const CommentHandle.first(),
        DocumentPartKind.insertion => const InsertionHandle.first(),
        DocumentPartKind.deletion => const DeletionHandle.first(),
        DocumentPartKind.equation => const EquationHandle.first(),
        DocumentPartKind.image => const ImageHandle.first(),
        DocumentPartKind.chart => const ChartHandle.first(),
      };

  /// The handle [text] spells, or null when it spells none: an unknown
  /// prefix, a number of 0, a leading zero, or anything around it.
  static DocumentPartHandle<DocumentPart>? parse(String text) {
    final match = _spelling.matchAsPrefix(text);
    if (match == null) return null;
    final prefix = match[1];
    final digits = match[2];
    if (prefix == null || digits == null) return null;
    final number = int.tryParse(digits);
    if (number == null) return null;
    for (final kind in DocumentPartKind.values) {
      if (kind.prefix == prefix) return _numbered(kind, number);
    }
    return null;
  }

  static DocumentPartHandle<DocumentPart> _numbered(
    DocumentPartKind kind,
    int number,
  ) => switch (kind) {
    DocumentPartKind.comment => CommentHandle._(number),
    DocumentPartKind.insertion => InsertionHandle._(number),
    DocumentPartKind.deletion => DeletionHandle._(number),
    DocumentPartKind.equation => EquationHandle._(number),
    DocumentPartKind.image => ImageHandle._(number),
    DocumentPartKind.chart => ChartHandle._(number),
  };

  /// Every handle's spelling, for a JSON schema `pattern`:
  /// `^(c|i|d|eq|im|ch)([1-9][0-9]*)$`.
  static final String pattern =
      '^(${DocumentPartKind.values.map((k) => k.prefix).join('|')})'
      r'([1-9][0-9]*)$';

  static final RegExp _spelling = RegExp(pattern);

  DocumentPartKind get kind;

  /// Its place among the parts of [kind], from 1.
  final int number;

  /// The next part of the same kind in reading order: `c2` after `c1`.
  DocumentPartHandle<P> get next;

  /// Asks [reader] for the part this handle names, by the method for its
  /// kind, so the answer has this handle's part type.
  Future<Outcome<P>> _readFrom(ReadsDocumentParts reader, Uint8List document);

  /// Its spelling, as the text and a tool's input carry it.
  String toJson() => '${kind.prefix}$number';

  @override
  String toString() => toJson();

  @override
  bool operator ==(Object other) =>
      other is DocumentPartHandle<DocumentPart> &&
      other.kind == kind &&
      other.number == number;

  @override
  int get hashCode => Object.hash(kind, number);
}

final class CommentHandle extends DocumentPartHandle<CommentPart> {
  const CommentHandle.first() : super._(1);
  const CommentHandle._(super.number) : super._();

  @override
  DocumentPartKind get kind => DocumentPartKind.comment;

  @override
  CommentHandle get next => CommentHandle._(number + 1);

  @override
  Future<Outcome<CommentPart>> _readFrom(
    ReadsDocumentParts reader,
    Uint8List document,
  ) => reader.readComment(document, this);
}

final class InsertionHandle extends DocumentPartHandle<InsertionPart> {
  const InsertionHandle.first() : super._(1);
  const InsertionHandle._(super.number) : super._();

  @override
  DocumentPartKind get kind => DocumentPartKind.insertion;

  @override
  InsertionHandle get next => InsertionHandle._(number + 1);

  @override
  Future<Outcome<InsertionPart>> _readFrom(
    ReadsDocumentParts reader,
    Uint8List document,
  ) => reader.readInsertion(document, this);
}

final class DeletionHandle extends DocumentPartHandle<DeletionPart> {
  const DeletionHandle.first() : super._(1);
  const DeletionHandle._(super.number) : super._();

  @override
  DocumentPartKind get kind => DocumentPartKind.deletion;

  @override
  DeletionHandle get next => DeletionHandle._(number + 1);

  @override
  Future<Outcome<DeletionPart>> _readFrom(
    ReadsDocumentParts reader,
    Uint8List document,
  ) => reader.readDeletion(document, this);
}

final class EquationHandle extends DocumentPartHandle<EquationPart> {
  const EquationHandle.first() : super._(1);
  const EquationHandle._(super.number) : super._();

  @override
  DocumentPartKind get kind => DocumentPartKind.equation;

  @override
  EquationHandle get next => EquationHandle._(number + 1);

  @override
  Future<Outcome<EquationPart>> _readFrom(
    ReadsDocumentParts reader,
    Uint8List document,
  ) => reader.readEquation(document, this);
}

final class ImageHandle extends DocumentPartHandle<ImagePart> {
  const ImageHandle.first() : super._(1);
  const ImageHandle._(super.number) : super._();

  @override
  DocumentPartKind get kind => DocumentPartKind.image;

  @override
  ImageHandle get next => ImageHandle._(number + 1);

  @override
  Future<Outcome<ImagePart>> _readFrom(
    ReadsDocumentParts reader,
    Uint8List document,
  ) => reader.readImage(document, this);
}

final class ChartHandle extends DocumentPartHandle<ChartPart> {
  const ChartHandle.first() : super._(1);
  const ChartHandle._(super.number) : super._();

  @override
  DocumentPartKind get kind => DocumentPartKind.chart;

  @override
  ChartHandle get next => ChartHandle._(number + 1);

  @override
  Future<Outcome<ChartPart>> _readFrom(
    ReadsDocumentParts reader,
    Uint8List document,
  ) => reader.readChart(document, this);
}

/// Reads one part of a document, given the document's bytes and the part's
/// handle, one method per kind. A handle the document has no part for is
/// [NothingRan].
abstract interface class ReadsDocumentParts {
  Future<Outcome<CommentPart>> readComment(
    Uint8List document,
    CommentHandle handle,
  );

  Future<Outcome<InsertionPart>> readInsertion(
    Uint8List document,
    InsertionHandle handle,
  );

  Future<Outcome<DeletionPart>> readDeletion(
    Uint8List document,
    DeletionHandle handle,
  );

  Future<Outcome<EquationPart>> readEquation(
    Uint8List document,
    EquationHandle handle,
  );

  Future<Outcome<ImagePart>> readImage(Uint8List document, ImageHandle handle);

  Future<Outcome<ChartPart>> readChart(Uint8List document, ChartHandle handle);
}

/// Reading a part by any handle, such as one just parsed from a tool's
/// input.
extension ReadsAnyDocumentPart on ReadsDocumentParts {
  /// The part [handle] names, by the method for its kind.
  Future<Outcome<P>> read<P extends DocumentPart>(
    Uint8List document,
    DocumentPartHandle<P> handle,
  ) => handle._readFrom(this, document);
}
