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
/// order.
///
/// Made only by counting, [DocumentPartHandle.first] then [next], so a
/// number below 1 cannot be built. [parse] reads one back from text.
final class DocumentPartHandle {
  const DocumentPartHandle._(this.kind, this.number);

  /// The first part of [kind] in reading order: `c1` for a comment.
  const DocumentPartHandle.first(DocumentPartKind kind) : this._(kind, 1);

  /// The handle [text] spells, or null when it spells none: an unknown
  /// prefix, a number of 0, a leading zero, or anything around it.
  static DocumentPartHandle? parse(String text) {
    final match = _spelling.matchAsPrefix(text);
    if (match == null) return null;
    final prefix = match[1];
    final digits = match[2];
    if (prefix == null || digits == null) return null;
    final number = int.tryParse(digits);
    if (number == null) return null;
    for (final kind in DocumentPartKind.values) {
      if (kind.prefix == prefix) return DocumentPartHandle._(kind, number);
    }
    return null;
  }

  /// Every handle's spelling, for a JSON schema `pattern`:
  /// `^(c|i|d|eq|im|ch)[1-9][0-9]*$`.
  static final String pattern =
      '^(${DocumentPartKind.values.map((k) => k.prefix).join('|')})'
      r'([1-9][0-9]*)$';

  static final RegExp _spelling = RegExp(pattern);

  final DocumentPartKind kind;

  /// Its place among the parts of [kind], from 1.
  final int number;

  /// The next part of the same kind in reading order: `c2` after `c1`.
  DocumentPartHandle get next => DocumentPartHandle._(kind, number + 1);

  /// Its spelling, as the text and a tool's input carry it.
  String toJson() => '${kind.prefix}$number';

  @override
  String toString() => toJson();

  @override
  bool operator ==(Object other) =>
      other is DocumentPartHandle &&
      other.kind == kind &&
      other.number == number;

  @override
  int get hashCode => Object.hash(kind, number);
}
