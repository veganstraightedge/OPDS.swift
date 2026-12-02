//
// Feed.swift
// OPDS
//

import Foundation

extension OPDS {
  /// An OPDS catalog feed: an Atom feed (OPDS 1.2), or a JSON feed (OPDS 2.0).
  public struct Feed: Equatable, Hashable, Sendable {
    /// Whether a feed lists publications or links to browse.
    public enum Kind: Equatable, Hashable, Sendable {
      case navigation
      case acquisition
    }

    /// `atom:id` (OPDS 1.2); OPDS 2.0 has none.
    public var identifier: String?

    public var title: String
    public var subtitle: String?

    /// When the feed last changed: `atom:updated` (OPDS 1.2), `modified` (OPDS 2.0).
    public var updated: Date?

    /// `atom:icon` (OPDS 1.2).
    public var icon: String?

    public var authors: [Contributor]

    /// The feed's own links, such as self, start, search, and next, but not its facets.
    public var links: [Link]

    /// Links to browse: OPDS 2.0's navigation, or OPDS 1.2's entries without acquisition links.
    public var navigation: [Link]

    public var publications: [Publication]

    /// OPDS 2.0's groups.
    public var groups: [Group]

    /// Facet links, grouped as the feed groups them.
    public var facetGroups: [FacetGroup]

    /// How many items there are in all: `numberOfItems` (OPDS 2.0), `opensearch:totalResults` (OPDS 1.2).
    public var numberOfItems: Int?

    /// How many items a page holds: `itemsPerPage` (OPDS 2.0), `opensearch:itemsPerPage` (OPDS 1.2).
    public var itemsPerPage: Int?

    /// The page this is, from 1 (OPDS 2.0).
    public var currentPage: Int?

    /// The index of this page's first item, from 1 (OPDS 1.2's `opensearch:startIndex`).
    public var startIndex: Int?

    public init(
      identifier: String? = nil,
      title: String,
      subtitle: String? = nil,
      updated: Date? = nil,
      icon: String? = nil,
      authors: [Contributor] = [],
      links: [Link] = [],
      navigation: [Link] = [],
      publications: [Publication] = [],
      groups: [Group] = [],
      facetGroups: [FacetGroup] = [],
      numberOfItems: Int? = nil,
      itemsPerPage: Int? = nil,
      currentPage: Int? = nil,
      startIndex: Int? = nil
    ) {
      self.identifier = identifier
      self.title = title
      self.subtitle = subtitle
      self.updated = updated
      self.icon = icon
      self.authors = authors
      self.links = links
      self.navigation = navigation
      self.publications = publications
      self.groups = groups
      self.facetGroups = facetGroups
      self.numberOfItems = numberOfItems
      self.itemsPerPage = itemsPerPage
      self.currentPage = currentPage
      self.startIndex = startIndex
    }

    /// An acquisition feed when it has publications, else a navigation feed.
    public var kind: Kind {
      publications.isEmpty ? .navigation : .acquisition
    }

    public var selfLink: Link? { link(rel: "self") }
    public var startLink: Link? { link(rel: "start") }
    public var searchLink: Link? { link(rel: "search") }
    public var nextLink: Link? { link(rel: "next") }

    /// The link with the "previous" or "prev" relation.
    public var previousLink: Link? { link(rel: "previous") ?? link(rel: "prev") }

    public var firstLink: Link? { link(rel: "first") }
    public var lastLink: Link? { link(rel: "last") }
    public var upLink: Link? { link(rel: "up") }

    /// The first of the feed's links with the relation `rel`.
    public func link(rel: String) -> Link? {
      links.first { $0.has(rel: rel) }
    }
  }
}

extension OPDS.Feed {
  /// Reads an OPDS 1.2 Atom feed.
  public init(atom data: Data) throws {
    self = try AtomReader(data: data).feed()
  }
}

extension OPDS.Feed {
  /// Reads an OPDS 2.0 JSON feed.
  public init(json data: Data) throws {
    self = try JSONReader(data: data).feed()
  }
}

extension OPDS.Feed {
  /// Reads an OPDS 1.2 Atom feed or an OPDS 2.0 JSON feed, told apart by their first character.
  ///
  /// A UTF-8 byte order mark and whitespace before it are skipped. A `<` starts Atom, and a `{`
  /// starts JSON.
  public init(data: Data) throws {
    var bytes = data[...]
    if bytes.starts(with: [0xEF, 0xBB, 0xBF]) {
      bytes = bytes.dropFirst(3)
    }
    let whitespace: Set<UInt8> = [0x20, 0x09, 0x0A, 0x0D]
    switch bytes.first(where: { !whitespace.contains($0) }) {
    case UInt8(ascii: "<"): self = try OPDS.Feed(atom: data)
    case UInt8(ascii: "{"): self = try OPDS.Feed(json: data)
    default: throw OPDS.ParseError.unrecognizedFormat
    }
  }
}

extension OPDS.Feed {
  /// The feed as OPDS 1.2 Atom, in UTF-8.
  ///
  /// Navigation links become entries; groups' links and publications become entries, each with a
  /// "collection" link to its group. OPDS 2.0's acquisition relations are written in OPDS 1.2's form.
  /// Without an `updated` date, no `atom:updated` is written, though Atom wants one.
  public func atom() -> Data {
    AtomWriter().feed(self)
  }
}

extension OPDS.Feed {
  /// The feed as OPDS 2.0 JSON, pretty-printed with sorted keys.
  ///
  /// OPDS 1.2's acquisition relations are written in OPDS 2.0's form, and blank values are left out.
  public func json() throws -> Data {
    try JSONWriter().feed(self)
  }
}
