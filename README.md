# OPDS.swift

Reads and writes [OPDS](https://opds.io) catalog feeds: OPDS 1.2 (Atom XML), OPDS 2.0 (JSON), and the [OPDS Page Streaming Extension](https://anansi-project.github.io/docs/category/opds-pse).

It's the Swift counterpart of [opds-feed](https://github.com/veganstraightedge/opds-feed).

## Installation

```swift
dependencies: [
  .package(url: "https://github.com/veganstraightedge/OPDS.swift.git", from: "0.1.0")
]
```

## Usage

Every type is nested in `OPDS`, so `OPDS.Link` doesn't clash with SwiftUI's `Link`.

### Reading

```swift
import OPDS

let feed = try OPDS.Feed(data: data)    // Atom or JSON, told apart by the first character
// or OPDS.Feed(atom: data), OPDS.Feed(json: data)

feed.title
feed.kind                                // .navigation or .acquisition
feed.navigation                          // [OPDS.Link] to browse
feed.publications                        // [OPDS.Publication]
feed.groups                              // OPDS 2.0 groups
feed.facetGroups                         // facets, by group
feed.nextLink?.href                      // also selfLink, startLink, searchLink, previousLink, firstLink, lastLink, upLink

for publication in feed.publications {
  publication.title
  publication.authors.map(\.name)
  publication.coverLink?.href
  publication.acquisitionLinks           // [OPDS.Link], with type, prices, and indirect acquisitions
}

let entry = try OPDS.Publication(atom: data)    // an OPDS 1.2 entry document
let publication = try OPDS.Publication(json: data)    // an OPDS 2.0 publication
```

- An OPDS 1.2 entry with an acquisition or page streaming link is a publication. Any other entry is a navigation link, titled with the entry's title; its content isn't kept.
- Blank values, such as an empty `<name></name>`, are `nil` or left out.
- Links keep their relations as read: `http://opds-spec.org/acquisition/open-access` from Atom, `download` or either from JSON. `OPDS.Relation.opds1(_:)` and `opds2(_:)` translate between them, and `isAcquisition` knows both.
- Hrefs are kept as written. Resolving relative ones against the feed's URL is up to you.
- A malformed document throws an `OPDS.ParseError`, as does a feed or publication with no title.

### Writing

```swift
let atom = feed.atom()          // OPDS 1.2 Atom, as UTF-8 Data
let json = try feed.json()      // OPDS 2.0 JSON, pretty-printed with sorted keys

let catalog = OPDS.Feed(
  title: "My catalog",
  updated: Date(),
  links: [OPDS.Link(href: "/opds", rels: ["self"], type: OPDS.MediaType.navigationFeed)],
  navigation: [OPDS.Link(href: "/opds/new", rels: [OPDS.Relation.sortNew], type: OPDS.MediaType.acquisitionFeed, title: "New")]
)
```

- Each format is written in its own vocabulary: Atom gets OPDS 1.2's acquisition relations, and JSON gets OPDS 2.0's short names.
- Atom output is deterministic: with no `updated` date, no `<updated>` is written, rather than the current time. Navigation links become entries with the "subsection" relation when they have none. Groups become entries, each with a "collection" link to its group.
- JSON output leaves out blank values, writes one relation as a string and several as an array, and lists contributors under their role, such as `translator`.

### Page streaming

[OPDS-PSE 1.2](https://anansi-project.github.io/docs/opds-pse/specs/v1.2) links stream a comic's pages one image at a time:

```swift
if let stream = publication.pageStreamLink, let pages = stream.pageStream {
  for page in 0..<pages.count {    // pages are numbered from 0
    let href = stream.pageHref(pageNumber: page, maxWidth: 1080)
  }
  pages.lastRead          // as the server gives it: PSE 1.2 numbers it from 1
  pages.lastReadDate
}
```

`{pageNumber}` and `{maxWidth}` are filled in, even when the server percent-encoded their braces (`%7BpageNumber%7D`), as LANraragi does. Without a `maxWidth`, `{maxWidth}` is left blank. `pageURL(pageNumber:maxWidth:)` returns a `URL`.

OPDS 2.0 has no page streaming extension. In JSON, a page streaming link is written as a templated link with the same relation and `pse:count`, `pse:lastRead`, and `pse:lastReadDate` properties, and read back the same way.

### Search

An OPDS 2.0 search link is an RFC 6570 template:

```swift
feed.searchLink?.expand(["query": "jules verne"])
// https://catalog.feedbooks.com/search.json?query=jules%20verne
```

An OPDS 1.2 search link points to an OpenSearch description:

```swift
let description = try OPDS.OpenSearchDescription(xml: data)
description.atomURL?.searchHref(terms: "jules verne")
// https://catalog.feedbooks.com/search.atom?query=jules%20verne
description.url(type: "text/html")?.searchHref(terms: "verne", parameters: ["count": "20"])
```

`atomURL` prefers an OPDS feed's URL to a plain Atom one. Missing parameters get OpenSearch's defaults: `startPage` and `startIndex` are 1, and the rest are left blank. `description.xml()` writes the description back out.

### Media types and relations

`OPDS.MediaType` names the feed types, such as `navigationFeed`, `acquisitionFeed`, `opdsJSON`, and `openSearchDescription`. `OPDS.Relation` names the relations, such as `acquisition`, `openAccess`, `buy`, `image`, `thumbnail`, `facet`, `sortNew`, and `pageStream`.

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

The tests read real feeds from `Tests/OPDSTests/Fixtures/`, so they need no network. They were saved on 2026-12-02 from:

- the [COPS](https://github.com/seblucas/cops) demo (cops-demo.slucas.fr)
- the Feedbooks / Cantook catalog (catalog.feedbooks.com)
- the [LANraragi](https://github.com/Difegue/LANraragi) demo (lrr.tvc-16.science)
- the OPDS 2.0 test catalog (test.opds.io)
- Standard Ebooks' OpenSearch description (standardebooks.org/opensearch). Its OPDS feeds now need a patron login, so only its OpenSearch description is used.

The `spec-*` files are the examples in the [OPDS 1.2](https://specs.opds.io/opds-1.2), [OPDS 2.0](https://specs.opds.io/opds-2.0), and [OPDS-PSE 1.2](https://anansi-project.github.io/docs/opds-pse/specs/v1.2) specs.

## License

[MIT](LICENSE.md)
