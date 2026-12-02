# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] - 2026-12-02

### Added

- **The package's scaffolding**: the `OPDS` library, scripts, CI, and `swift format` settings.
- **`OPDS.MediaType`**: the media types of OPDS 1.2 feeds and entries, OPDS 2.0 feeds and publications, and OpenSearch descriptions.
- **`OPDS.Relation`**: the link relations OPDS and the Page Streaming Extension define, and `opds1(_:)` / `opds2(_:)` to translate acquisition relations between OPDS 1.2's URIs and OPDS 2.0's short names.
- **`OPDS.Link`**: a link with its relations, type, title, image size, item count, facet group, prices, indirect acquisitions, and Page Streaming Extension details. `expand(_:)` fills in an OPDS 2.0 URI template, such as a search link's `{?query}`.
- **`OPDS.Link.pageHref(pageNumber:maxWidth:)`** and **`pageURL(pageNumber:maxWidth:)`**: one page of an OPDS Page Streaming Extension stream, with `{pageNumber}` and `{maxWidth}` filled in, even when the server percent-encoded their braces.
- **`OPDS.Price`**, **`OPDS.IndirectAcquisition`**, **`OPDS.PageStream`**: what an acquisition costs, what it ends up giving, and how many pages a stream has and where reading left off.
- **`OPDS.Feed`**: a catalog feed's title, links, navigation, publications, groups, facet groups, and paging, with `selfLink`, `startLink`, `searchLink`, `nextLink`, `previousLink`, `firstLink`, `lastLink`, `upLink`, and `kind` (navigation or acquisition).
- **`OPDS.Publication`**: a publication's metadata, links, and images, with `acquisitionLinks`, `pageStreamLink`, `coverLink`, and `thumbnailLink`.
- **`OPDS.Contributor`**, **`OPDS.Subject`**, **`OPDS.Series`**, **`OPDS.Group`**, **`OPDS.FacetGroup`**: who made a publication, what it's about, the series it's in, and a feed's groups and facets.
- **`OPDS.Feed(atom:)`**: reads an OPDS 1.2 Atom feed, its facets grouped by `opds:facetGroup`, and its OpenSearch paging. Entries without an acquisition or page streaming link are read as navigation links, titled with the entry's title.
- **`OPDS.Publication(atom:)`**: reads an OPDS 1.2 catalog entry, with Dublin Core metadata under either namespace, `opf:role`, `schema:Series`, prices, indirect acquisitions, and Page Streaming Extension attributes. Blank values, such as an empty `<name>`, are left out.
- **`OPDS.Feed(json:)`** and **`OPDS.Publication(json:)`**: read an OPDS 2.0 feed and publication, with its navigation, publications, groups, facets, and paging. Values OPDS 2.0 lets be a string, an object, or an array of either, such as authors, subjects, and series, are read in every form; a language map's English value is read as its title.
- **`OPDS.Feed(data:)`**: reads a feed in either format, told apart by its first character.
- **`OPDS.OpenSearchDescription(xml:)`**: reads an OpenSearch 1.1 description, with its URLs and images. `url(type:)` finds a URL by its results' type, and `atomURL` prefers an OPDS feed's.
- **`OPDS.OpenSearchDescription.xml()`**: writes an OpenSearch 1.1 description.
- **`OPDS.OpenSearchURL.searchHref(terms:parameters:)`**: a search URL template with the search terms and other parameters filled in and percent-encoded, and OpenSearch's defaults for missing ones.
- **`OPDS.Feed.atom()`** and **`OPDS.Publication.atom()`**: write OPDS 1.2 Atom, with every namespace declared on the root. Navigation links and groups' contents become entries, groups' with a "collection" link; OPDS 2.0's acquisition relations are written in OPDS 1.2's form. Output is the same from run to run: with no `updated` date, none is written. Uses [AEXML](https://github.com/tadija/AEXML).
- **`OPDS.Feed.json()`** and **`OPDS.Publication.json()`**: write OPDS 2.0 JSON, pretty-printed with sorted keys and without blank values. OPDS 1.2's acquisition relations are written in OPDS 2.0's form, contributors are listed under their role's key, and page streaming links are templated links with `pse:` properties.
- **`OPDS.ParseError`**: why a document couldn't be read, such as malformed XML or a missing title.
