# Changelog

## 0.2.0

- **Breaking:** `DocumentPartHandle<P>` is sealed, with one case per kind
  (`CommentHandle`, `InsertionHandle`, `DeletionHandle`, `EquationHandle`,
  `ImageHandle`, `ChartHandle`), and `P` is the part it names. A type
  written as a plain `DocumentPartHandle` is now
  `DocumentPartHandle<DocumentPart>`. `first(kind)` is a static method, so
  it is no longer `const`; `CommentHandle.first()` and the others are.
  `parse`, `next`, `toJson`, `pattern` and the spelling are unchanged.
- `DocumentPart`, what reading a part gives, one case per kind, each
  taking only its own kind of handle: `CommentPart`, `InsertionPart`,
  `DeletionPart`, `EquationPart`, `ImagePart` (`EmbeddedImagePart` or
  `LinkedImagePart`) and `ChartPart`, with `toJson` and a strict
  `DocumentPart.fromJson`.
- `RecordedTime`: a comment's or tracked change's date, either
  `RecordedTimeUtc` or `RecordedTimeWithoutZone`.
- `ImageMediaType`: a `KnownImageMediaType` of an `ImageFormat`, or an
  `OtherImageMediaType`.
- `ReadsDocumentParts`, the interface a driver implements, one method per
  kind, and `read(document, handle)` for any handle, whose answer has the
  handle's part type.
- Depends on `checked_json` and `is_outcome_vocabulary`.

## 0.1.0

- `DocumentPartKind`: comment, insertion, deletion, equation, image and
  chart, each with its handle prefix.
- `DocumentPartHandle`: a kind and its number in reading order, made by
  `first` and `next`, read back by `parse`, spelled by `toJson`, with the
  spelling's `pattern` for a tool input schema.
