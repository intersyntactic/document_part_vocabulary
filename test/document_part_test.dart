import 'package:is_document_part_vocabulary/is_document_part_vocabulary.dart';
import 'package:test/test.dart';

void main() {
  group('counting', () {
    test('starts at 1 and goes up by 1', () {
      const first = DocumentPartHandle.first(DocumentPartKind.comment);
      expect(first.toJson(), 'c1');
      expect(first.next.toJson(), 'c2');
      expect(first.next.next.number, 3);
      expect(first.next.kind, DocumentPartKind.comment);
    });

    test('each kind spells its own prefix', () {
      expect(
        [
          for (final kind in DocumentPartKind.values)
            DocumentPartHandle.first(kind).toJson(),
        ],
        ['c1', 'i1', 'd1', 'eq1', 'im1', 'ch1'],
      );
    });
  });

  group('parse', () {
    test('reads back every spelling it makes', () {
      for (final kind in DocumentPartKind.values) {
        var handle = DocumentPartHandle.first(kind);
        for (var i = 0; i < 12; i++) {
          expect(DocumentPartHandle.parse(handle.toJson()), handle);
          handle = handle.next;
        }
      }
    });

    test('tells kinds that share a first letter apart', () {
      expect(DocumentPartHandle.parse('c3')?.kind, DocumentPartKind.comment);
      expect(DocumentPartHandle.parse('ch3')?.kind, DocumentPartKind.chart);
      expect(DocumentPartHandle.parse('i3')?.kind, DocumentPartKind.insertion);
      expect(DocumentPartHandle.parse('im3')?.kind, DocumentPartKind.image);
    });

    test('returns null for anything that is not a handle', () {
      for (final text in [
        '',
        'c',
        'c0',
        'c01',
        'c-1',
        'C1',
        ' c1',
        'c1 ',
        'c1x',
        'x1',
        'h1',
        '[^1]',
        'e1',
        'c99999999999999999999999',
      ]) {
        expect(DocumentPartHandle.parse(text), isNull, reason: text);
      }
    });
  });

  test('the pattern is the one a tool input schema carries', () {
    expect(DocumentPartHandle.pattern, r'^(c|i|d|eq|im|ch)([1-9][0-9]*)$');
  });

  test('equal by kind and number', () {
    expect(
      DocumentPartHandle.first(DocumentPartKind.image).next,
      DocumentPartHandle.parse('im2'),
    );
    expect(
      DocumentPartHandle.first(DocumentPartKind.image).hashCode,
      DocumentPartHandle.parse('im1').hashCode,
    );
    expect(
      DocumentPartHandle.parse('c1'),
      isNot(DocumentPartHandle.parse('ch1')),
    );
  });
}
