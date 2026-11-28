# is_document_part_vocabulary

The handle of one part of a document whose content its text does not
hold. When a Word document is read as text, a comment, a tracked insertion
or deletion, an equation, an image or a chart leaves a hole that names it
by a handle such as `c1` or `im2`. Something that reads that part back
later asks for it by the document and the handle.

- `DocumentPartKind` is the closed set of kinds, each with its prefix:
  `c` comment, `i` insertion, `d` deletion, `eq` equation, `im` image,
  `ch` chart.
- `DocumentPartHandle` is a kind and a number, counted from 1 in reading
  order among the parts of that kind. It is made only by counting,
  `DocumentPartHandle.first(kind)` then `.next`, so a handle numbered 0 or
  below can't be built. `DocumentPartHandle.parse` reads one back from text
  and returns null for anything that isn't a handle: an unknown prefix, `0`,
  a leading zero, or spaces around it.
- `toJson` gives the spelling. `DocumentPartHandle.pattern` is that
  spelling as a regular expression, for a tool input schema's `pattern`.

A handle means something only together with the document it came from
and the reading order that numbered it. This package fixes the spelling.
It does not fix the count: whatever reads a part back has to walk the
document in the same order as whatever handed out the handle.

Adding a kind is a breaking change, since a `switch` over the kinds has to
handle it.

It holds types and does nothing, and depends on nothing but `dart:core`.
