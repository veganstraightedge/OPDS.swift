# TODO

## Decisions to review

- **Page streaming in OPDS 2.0 JSON.** OPDS 2.0 has no PSE mapping. A page streaming link is written as a Link Object with the `http://vaemendis.net/opds-pse/stream` relation, `"templated": true`, and `pse:count`, `pse:lastRead`, and `pse:lastReadDate` in its `properties`, and read back the same way. Reading Atom also marks a page streaming link `templated`, so a link reads the same from either format.
- **PSE `lastRead` kept as given.** PSE 1.2 says `lastRead` numbers pages from 1, while the stream's `{pageNumber}` numbers them from 0. The number is kept as the server gives it, and documented.
- **`{maxWidth}` with no width.** PSE 1.2 says a client must replace it, so `pageHref(pageNumber:)` replaces it with "".
- **XMLParser for reading, AEXML for writing.** Foundation's `XMLParser` (with `shouldProcessNamespaces`) reads XML into a small internal element tree, since AEXML doesn't resolve namespaces and feeds use whatever prefixes they like (`dc:` for DCMI Terms, for one). `XMLParser` reports attributes with their prefixes, so the reader tracks the prefixes in scope to resolve `pse:count`, `opds:facetGroup`, and the rest. AEXML writes, with every namespace declared on the root.
- **JSON read and written through an internal `JSONValue` enum** (Codable), rather than a Codable struct per type with custom `init(from:)`, since OPDS 2.0 allows a string, an object, or an array of either in so many places. Numbers are decoded as `Decimal`, so prices stay exact.
- **Navigation entry content dropped.** An OPDS 1.2 entry without an acquisition or page streaming link becomes a navigation `Link`, titled with the entry's title; its `atom:content` / `atom:summary` is dropped, since `Link` has no field for it. Its href is the entry's first link to an Atom document, or else its first link.
- **Entries without acquisition links are navigation, even when they describe a book.** Feedbooks' JSON search results include publications whose only link is "self" (behind authentication). Written to Atom and read back, they become navigation links. That's what the design's 1.2 rule says; reading `atom:entry` with a self link of the entry type as a publication would keep them.
- **Contributor roles kept as-is.** `opf:role="nrt"` stays "nrt"; there's no MARC relator mapping to OPDS 2.0's keys. Writing JSON, a contributor whose role OPDS 2.0 has no key for goes under `contributor` with a `role` property, and reading JSON, an object's own `role` wins over the key it's under (the OPDS 2.0 test catalog has `"contributor": {"name": "Janet Singer", "role": "sng"}`). A contributor with no role is written under `contributor` and so reads back with the role "contributor".
- **Relation translation between versions.** The model keeps relations as read. Writing JSON translates OPDS 1.2's acquisition URIs to OPDS 2.0's short names (and de-duplicates, so `[".../sample", "preview"]` becomes `"preview"`); writing Atom translates the other way. An Atom link has one `rel`, so only a link's first relation is written to Atom.
- **No `updated` element when there's no date.** Atom wants `atom:updated`, but writing the current time would make output differ from run to run, so none is written. Navigation entries use the feed's `updated`.
- **Atom IDs when there are none.** A feed or entry with no identifier gets its self link's href, or else its title, as its `atom:id`, so output is deterministic.
- **Images without a relation become covers in Atom.** OPDS 2.0 images have no relation, but OPDS 1.2 tells images from other links by theirs, so writing Atom gives such an image the `http://opds-spec.org/image` relation. Image sizes don't survive Atom.
- **Categories.** A subject is written as `<category term="code or name" label="name">`. A subject with no code reads back from Atom with its name as its code.
- **Required titles.** A feed, group, facet group, or publication without a title throws `ParseError.missingTitle`, in either format, as both specs require one. An Atom document that isn't a feed or entry throws `notAtom`; an OpenSearch document without a `ShortName` throws `notOpenSearchDescription` (an error case the design didn't list).
- **Language maps.** A title written as a language map reads as its "en" value, or else the value of its alphabetically first language, since JSON objects have no order once decoded.
- **One or many in JSON.** Authors, each contributor role, subjects, series, and relations are written as a single value when there's one and an array when there are several.
- **Text is trimmed.** Every text value read, summaries and content included, has its surrounding whitespace removed, and whitespace-only values are blank. HTML and XHTML content is read as its text content: markup inside `type="xhtml"` (or COPS' unescaped `type="text/html"`) is dropped, while escaped HTML in `type="html"` stays as its markup text. Summaries and content are written with `type="text"`.
- **Series positions** are read from numbers or numeric strings (Feedbooks writes `"position": "3"`), and written as numbers.
- **Prices.** Only a link's first price is written to JSON, which allows one.
- **Lost between formats.** Atom has no `numberOfPages`, `currentPage`, contributor `sortAs`/`identifier`, image sizes, or templated links; JSON has no feed `identifier`, `icon`, feed authors, `startIndex`, or `atom:content` apart from the description. Feedbooks' Atom has `schema:numberOfPages`, which isn't read.
- **OpenSearch.** `Query` examples, `Tags`, `Contact`, `LongName`, `Attribution`, `SyndicationRight`, and `AdultContent` aren't kept; only the first `Language` is. `atomURL` prefers a URL whose type is Atom with `profile=opds-catalog`, then any Atom type. Search terms and parameter values are percent-encoded, keeping only RFC 3986's unreserved characters.
- **Fixtures' provenance.** Saved 2026-12-02 from the COPS demo, the Feedbooks / Cantook catalog, the LANraragi demo, the OPDS 2.0 test catalog, and Standard Ebooks' OpenSearch description; `spec-*` files are the specs' own examples. Standard Ebooks' OPDS feeds now need a patron login, so only its OpenSearch description is used.

## TODO

- OPDS Authentication 1.0 documents.
- OPDS Progression.
- ODL (Open Distribution to Libraries) licenses, such as those in Feedbooks' JSON.
- Fetching feeds over HTTP: a client, with authentication.
- Serving feeds over HTTP.
- Helpers to resolve relative hrefs against a feed's URL.
- PSE 2.0, if the Anansi Project publishes one.
- Reading `schema:numberOfPages` and other schema.org metadata from Atom entries.
- Keeping a navigation entry's content.
- OpenSearch's `Query` examples and other optional elements.
