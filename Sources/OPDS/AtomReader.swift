//
// AtomReader.swift
// OPDS
//

import Foundation

/// Reads OPDS 1.2 Atom feeds and entries.
struct AtomReader {
  private let root: ParsedElement

  init(data: Data) throws {
    root = try ElementTree.parse(data)
  }

  /// The document as an entry.
  func entry() throws -> OPDS.Publication {
    guard root.namespace == XMLNamespace.atom, root.name == "entry" else { throw OPDS.ParseError.notAtom }
    return try publication(root)
  }

  /// The document as a feed.
  func feed() throws -> OPDS.Feed {
    guard root.namespace == XMLNamespace.atom, root.name == "feed" else { throw OPDS.ParseError.notAtom }

    var feed = OPDS.Feed(title: try title(of: root))
    feed.identifier = text(of: "id", in: root)
    feed.subtitle = text(of: "subtitle", in: root)
    feed.updated = text(of: "updated", in: root).flatMap(Timestamp.date(from:))
    feed.icon = text(of: "icon", in: root)
    feed.authors = contributors("author", in: root)
    feed.numberOfItems = openSearch("totalResults")
    feed.itemsPerPage = openSearch("itemsPerPage")
    feed.startIndex = openSearch("startIndex")

    for link in root.children("link", namespace: XMLNamespace.atom).compactMap(link) {
      if link.has(rel: OPDS.Relation.facet) {
        feed.facetGroups = adding(facet: link, to: feed.facetGroups)
      } else {
        feed.links.append(link)
      }
    }

    for entry in root.children("entry", namespace: XMLNamespace.atom) {
      if isPublication(entry) {
        feed.publications.append(try publication(entry))
      } else if let navigation = try navigationLink(entry) {
        feed.navigation.append(navigation)
      }
    }
    return feed
  }

  /// `groups` with `facet` added to the group its `opds:facetGroup` names, or to a new group at
  /// the end; facets naming no group go in a group titled "".
  private func adding(facet: OPDS.Link, to groups: [OPDS.FacetGroup]) -> [OPDS.FacetGroup] {
    var groups = groups
    let title = facet.facetGroup ?? ""
    if let index = groups.firstIndex(where: { $0.title == title }) {
      groups[index].links.append(facet)
    } else {
      groups.append(OPDS.FacetGroup(title: title, links: [facet]))
    }
    return groups
  }

  /// The number in the feed's OpenSearch element with this name.
  private func openSearch(_ name: String) -> Int? {
    root.child(name, namespace: XMLNamespace.openSearch)?.trimmedText.flatMap { Int($0) }
  }

  /// Whether an entry has an acquisition or page streaming link.
  private func isPublication(_ entry: ParsedElement) -> Bool {
    entry.children("link", namespace: XMLNamespace.atom).compactMap(link).contains { link in
      link.isAcquisition || link.has(rel: OPDS.Relation.pageStream)
    }
  }

  private func publication(_ entry: ParsedElement) throws -> OPDS.Publication {
    var publication = OPDS.Publication(title: try title(of: entry))
    publication.identifier = text(of: "id", in: entry)
    publication.subtitle = text(of: "subtitle", in: entry)
    publication.authors = contributors("author", in: entry)
    publication.contributors = contributors("contributor", in: entry)
    publication.publisher = dublinCore("publisher", in: entry)
    publication.language = dublinCore("language", in: entry)
    publication.published = dublinCore("issued", in: entry) ?? text(of: "published", in: entry)
    publication.updated = text(of: "updated", in: entry).flatMap(Timestamp.date(from:))
    publication.summary = text(of: "summary", in: entry)
    publication.content = text(of: "content", in: entry)
    publication.subjects = entry.children("category", namespace: XMLNamespace.atom).compactMap(subject)
    publication.series = entry.children("Series", namespace: XMLNamespace.schema).compactMap(series)

    for link in entry.children("link", namespace: XMLNamespace.atom).compactMap(link) {
      if link.has(rel: OPDS.Relation.image) || link.has(rel: OPDS.Relation.thumbnail) {
        publication.images.append(link)
      } else {
        publication.links.append(link)
      }
    }
    return publication
  }

  /// An `atom:category`: its label, or else its term, as the name.
  private func subject(_ element: ParsedElement) -> OPDS.Subject? {
    let code = element.attribute("term")
    guard let name = element.attribute("label") ?? code else { return nil }
    return OPDS.Subject(name: name, code: code, scheme: element.attribute("scheme"))
  }

  /// A `schema:Series`, with its `schema:name`, `schema:position`, and `schema:url` attributes.
  private func series(_ element: ParsedElement) -> OPDS.Series? {
    guard let name = element.attribute("name", namespace: XMLNamespace.schema) else { return nil }
    let position = element.attribute("position", namespace: XMLNamespace.schema).flatMap { Double($0) }
    return OPDS.Series(name: name, position: position, uri: element.attribute("url", namespace: XMLNamespace.schema))
  }

  /// The text of a DCMI Terms element, or else of the Dublin Core element with the same name.
  private func dublinCore(_ name: String, in parent: ParsedElement) -> String? {
    parent.child(name, namespace: XMLNamespace.dcterms)?.trimmedText
      ?? parent.child(name, namespace: XMLNamespace.dcElements)?.trimmedText
  }

  /// An entry with no acquisition or page streaming link, as a link to browse to: its first link
  /// to an Atom document, or else its first link, titled with the entry's title.
  private func navigationLink(_ entry: ParsedElement) throws -> OPDS.Link? {
    let links = entry.children("link", namespace: XMLNamespace.atom).compactMap(link)
    let feedLink = links.first { $0.type?.hasPrefix("application/atom+xml") ?? false } ?? links.first
    guard var navigation = feedLink else { return nil }
    navigation.title = try title(of: entry)
    return navigation
  }

  private func link(_ element: ParsedElement) -> OPDS.Link? {
    guard let href = element.attribute("href") else { return nil }
    var link = OPDS.Link(href: href)
    link.rels = element.attribute("rel").map { [$0] } ?? []
    link.type = element.attribute("type")
    link.title = element.attribute("title")
    link.count = element.attribute("count", namespace: XMLNamespace.thread).flatMap { Int($0) }
    link.facetGroup = element.attribute("facetGroup", namespace: XMLNamespace.opds)
    link.isActiveFacet = element.attribute("activeFacet", namespace: XMLNamespace.opds) == "true"
    link.prices = element.children("price", namespace: XMLNamespace.opds).compactMap(price)
    link.indirectAcquisitions = element.children("indirectAcquisition", namespace: XMLNamespace.opds).compactMap(
      indirectAcquisition)
    link.pageStream = pageStream(element)
    // A page streaming href is a template, like OPDS 2.0's templated links.
    link.templated = link.pageStream != nil
    return link
  }

  /// An `opds:price`: its `currencycode` attribute and its amount.
  private func price(_ element: ParsedElement) -> OPDS.Price? {
    guard let currency = element.attribute("currencycode"),
      let amount = element.trimmedText,
      let value = Decimal(string: amount, locale: Locale(identifier: "en_US_POSIX"))
    else { return nil }
    return OPDS.Price(currency: currency, value: value)
  }

  /// An `opds:indirectAcquisition`, and those nested in it.
  private func indirectAcquisition(_ element: ParsedElement) -> OPDS.IndirectAcquisition? {
    guard let type = element.attribute("type") else { return nil }
    let children = element.children("indirectAcquisition", namespace: XMLNamespace.opds).compactMap(indirectAcquisition)
    return OPDS.IndirectAcquisition(type: type, children: children)
  }

  /// A link's page streaming attributes, when it has a `pse:count`.
  private func pageStream(_ element: ParsedElement) -> OPDS.PageStream? {
    guard let count = element.attribute("count", namespace: XMLNamespace.pse).flatMap({ Int($0) }) else { return nil }
    return OPDS.PageStream(
      count: count,
      lastRead: element.attribute("lastRead", namespace: XMLNamespace.pse).flatMap { Int($0) },
      lastReadDate: element.attribute("lastReadDate", namespace: XMLNamespace.pse).flatMap(Timestamp.date(from:))
    )
  }

  /// The `atom:author` or `atom:contributor` elements with a name.
  private func contributors(_ name: String, in parent: ParsedElement) -> [OPDS.Contributor] {
    parent.children(name, namespace: XMLNamespace.atom).compactMap { element in
      guard let name = text(of: "name", in: element) else { return nil }
      let role = element.attribute("role", namespace: XMLNamespace.opf)
      return OPDS.Contributor(name: name, uri: text(of: "uri", in: element), role: role)
    }
  }

  private func title(of element: ParsedElement) throws -> String {
    guard let title = text(of: "title", in: element) else { throw OPDS.ParseError.missingTitle }
    return title
  }

  /// The text of the first Atom child element with this name, or `nil` when it's missing or blank.
  private func text(of name: String, in parent: ParsedElement) -> String? {
    parent.child(name, namespace: XMLNamespace.atom)?.trimmedText
  }
}
