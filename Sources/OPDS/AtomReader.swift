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
    feed.links = root.children("link", namespace: XMLNamespace.atom).compactMap(link)

    for entry in root.children("entry", namespace: XMLNamespace.atom) {
      if let navigation = try navigationLink(entry) {
        feed.navigation.append(navigation)
      }
    }
    return feed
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
