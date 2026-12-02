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
    return link
  }

  /// The `atom:author` or `atom:contributor` elements with a name.
  private func contributors(_ name: String, in parent: ParsedElement) -> [OPDS.Contributor] {
    parent.children(name, namespace: XMLNamespace.atom).compactMap { element in
      guard let name = text(of: "name", in: element) else { return nil }
      return OPDS.Contributor(name: name, uri: text(of: "uri", in: element))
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
