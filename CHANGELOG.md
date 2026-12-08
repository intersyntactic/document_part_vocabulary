# Changelog

## 0.5.0

- **Breaking:** `DocumentPart.fromJson` refuses with a `JsonFieldException`
  that never repeats what the sender wrote. An extra field is counted rather
  than named, and an unknown `stored` value is refused by listing the values
  it could have been, rather than echoing it. `JsonFieldException` is a
  `FormatException`, so a `catch` still catches it; only a caller that
  matched on the old message text must change.

## 0.4.0

- **Breaking:** depends on `checked_json` ^0.6.0, whose `JsonObject` is in
  `DocumentPart.fromJson` and `toJson`.
- A refusal names the field by its whole path, as `checked_json` 0.6.0 does,
  and a bad `bytes` field now says it should have been base64 whether it is
  missing, not a string, or not base64.

## 0.3.0

- Depends on `checked_json` ^0.5.0. No API change in this package.

## 0.2.0

- **Breaking:** `DocumentPartHandle` is sealed, with one case per kind
  (`CommentHandle`, `InsertionHandle`, `DeletionHandle`, `EquationHandle`,
  `ImageHandle`, `ChartHandle`), and each case's `next` is that case.
  `first(kind)` is a static method, so it is no longer `const`;
  `CommentHandle.first()` and the others are. `parse`, `next`, `toJson`,
  `pattern` and the spelling are unchanged.
- `DocumentPart`, what reading a part gives, one case per kind, each
  taking only its own kind of handle: `CommentPart`, `InsertionPart`,
  `DeletionPart`, `EquationPart`, `ImagePart` (`EmbeddedImagePart` or
  `LinkedImagePart`) and `ChartPart`, with `toJson` and a strict
  `DocumentPart.fromJson`.
- `RecordedTime`: a comment's or tracked change's date, either
  `RecordedTimeUtc` or `RecordedTimeWithoutZone`.
- `ImageMediaType`: a `KnownImageMediaType` of an `ImageFormat`, or an
  `OtherImageMediaType`.
- Depends on `checked_json`.

## 0.1.0

- `DocumentPartKind`: comment, insertion, deletion, equation, image and
  chart, each with its handle prefix.
- `DocumentPartHandle`: a kind and its number in reading order, made by
  `first` and `next`, read back by `parse`, spelled by `toJson`, with the
  spelling's `pattern` for a tool input schema.
