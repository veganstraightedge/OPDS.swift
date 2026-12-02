# OPDS.swift

Reads and writes [OPDS](https://opds.io) catalog feeds: OPDS 1.2 (Atom XML), OPDS 2.0 (JSON), and the [OPDS Page Streaming Extension](https://anansi-project.github.io/docs/category/opds-pse).

It's the Swift counterpart of [opds-feed](https://github.com/veganstraightedge/opds-feed).

## Installation

```swift
dependencies: [
  .package(url: "https://github.com/veganstraightedge/OPDS.swift.git", from: "0.1.0")
]
```

## Requirements

- Swift 6.4+
- macOS 27+ or iOS 27+

## Development

```sh
script/build    # swift build
script/test     # swift test
script/lint     # swift format lint --strict
script/format   # swift format --in-place
```

## License

[MIT](LICENSE.md)
