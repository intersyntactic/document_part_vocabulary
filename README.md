# is_document_part_vocabulary

One part of a document whose content its text does not hold. When a Word
document is read as text, a comment, a tracked insertion or deletion, an
equation, an image or a chart leaves a hole that names it by a handle,
such as `c1` or `im2`. Something that reads that part back later asks for
it by the document and the handle.

## Handles

- `DocumentPartKind` is the closed set of kinds, each with its prefix:
  `c` comment, `i` insertion, `d` deletion, `eq` equation, `im` image,
  `ch` chart.
- `DocumentPartHandle<P>` is a kind and a number, counted from 1 in
  reading order among the parts of that kind. It has one case per kind,
  such as `CommentHandle`, and `P` is the part it names. A handle is made
  only by counting, `DocumentPartHandle.first(kind)` (or
  `CommentHandle.first()`) then `.next`, so one numbered 0 or below can't
  be built. `DocumentPartHandle.parse` reads one back from text and returns
  null for anything that isn't a handle: an unknown prefix, `0`, a leading
  zero, or spaces around it.
- `toJson` gives the spelling. `DocumentPartHandle.pattern` is that
  spelling as a regular expression, for a tool input schema's `pattern`.

## Parts

`DocumentPart` is what reading a part gives, one case per kind. Each case
takes only its own kind of handle, so a comment carrying `im1` doesn't
compile.

- `CommentPart`: author, initials, date, its own text, the text it is
  anchored to, and the comment it replies to, if any. A reply is a comment
  of its own, with its own handle.
- `InsertionPart` and `DeletionPart`: author, date, and the text put in or
  taken out.
- `EquationPart`: the equation's Office Math Markup as stored.
- `ImagePart`: an `EmbeddedImagePart` with its `ImageMediaType` and its
  bytes as stored, or a `LinkedImagePart` with the URI its bytes are at.
  Either may have alt text and a title.
- `ChartPart`: the chart part's XML, which holds its type, title and
  cached copies of its series' names and values.

A date is a `RecordedTime`: `RecordedTimeUtc` when the document gives an
instant, or `RecordedTimeWithoutZone` for Word's `w:date`, a clock time in
a zone it doesn't name.

`toJson` and `DocumentPart.fromJson` carry a part as JSON. The handle says
which case it is. A read is strict: a field missing, extra or of the wrong
type is a `FormatException`.

## Reading

A driver implements `ReadsDocumentParts`, one method per kind, each given
the document's bytes and a handle of that kind, and answering with an
`Outcome` from `is_outcome_vocabulary`. `reader.read(document, handle)`
takes any handle and calls the method for its kind, so reading a
`CommentHandle` gives an `Outcome<CommentPart>`.

A handle means something only together with the document it came from
and the reading order that numbered it. This package fixes the spelling.
It does not fix the count: whatever reads a part back has to walk the
document in the same order as whatever handed out the handle.

Adding a kind is a breaking change, since a `switch` over the kinds has to
handle it.

It holds types and does nothing. It depends only on `checked_json` and
`is_outcome_vocabulary`.
