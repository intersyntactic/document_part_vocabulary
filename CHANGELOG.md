# Changelog

## 0.1.0

- `DocumentPartKind`: comment, insertion, deletion, equation, image and
  chart, each with its handle prefix.
- `DocumentPartHandle`: a kind and its number in reading order, made by
  `first` and `next`, read back by `parse`, spelled by `toJson`, with the
  spelling's `pattern` for a tool input schema.
