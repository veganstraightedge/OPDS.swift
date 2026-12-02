//
// JSONReader.swift
// OPDS
//

import Foundation

/// Reads OPDS 2.0 feeds and publications.
struct JSONReader {
  /// The OPDS 2.0 keys contributors other than authors are listed under, each their role.
  static let contributorRoles = [
    "translator", "editor", "artist", "illustrator", "letterer", "penciler", "colorist", "inker", "narrator", "contributor",
  ]

  private let root: JSONValue

  init(data: Data) throws {
    guard let root = try? JSONDecoder().decode(JSONValue.self, from: data), case .object = root else {
      throw OPDS.ParseError.notJSON
    }
    self.root = root
  }

  /// The document as a feed.
  func feed() throws -> OPDS.Feed {
    let metadata = root["metadata"]
    var feed = OPDS.Feed(title: try title(metadata))
    feed.subtitle = metadata?["subtitle"].flatMap(text)
    feed.updated = metadata?["modified"]?.string.flatMap(Timestamp.date(from:))
    feed.numberOfItems = metadata?["numberOfItems"]?.int
    feed.itemsPerPage = metadata?["itemsPerPage"]?.int
    feed.currentPage = metadata?["currentPage"]?.int
    feed.links = links(root["links"])
    feed.navigation = links(root["navigation"])
    feed.publications = try (root["publications"]?.list ?? []).map(publication)
    feed.groups = try (root["groups"]?.list ?? []).map(group)
    feed.facetGroups = try (root["facets"]?.list ?? []).map(facetGroup)
    return feed
  }

  /// The document as a publication.
  func publication() throws -> OPDS.Publication {
    try publication(root)
  }

  private func group(_ value: JSONValue) throws -> OPDS.Group {
    var group = OPDS.Group(title: try title(value["metadata"]))
    group.numberOfItems = value["metadata"]?["numberOfItems"]?.int
    group.links = links(value["links"])
    group.navigation = links(value["navigation"])
    group.publications = try (value["publications"]?.list ?? []).map(publication)
    return group
  }

  /// A facet group, whose link with a "self" relation is the active facet.
  private func facetGroup(_ value: JSONValue) throws -> OPDS.FacetGroup {
    var facets = links(value["links"])
    for index in facets.indices {
      facets[index].isActiveFacet = facets[index].has(rel: "self")
    }
    return OPDS.FacetGroup(title: try title(value["metadata"]), links: facets)
  }

  private func publication(_ value: JSONValue) throws -> OPDS.Publication {
    let metadata = value["metadata"]
    var publication = OPDS.Publication(title: try title(metadata))
    publication.identifier = metadata?["identifier"]?.string
    publication.subtitle = metadata?["subtitle"].flatMap(text)
    publication.authors = (metadata?["author"]?.list ?? []).compactMap { contributor($0, role: nil) }
    for role in Self.contributorRoles {
      publication.contributors += (metadata?[role]?.list ?? []).compactMap { contributor($0, role: role) }
    }
    publication.publisher = metadata?["publisher"]?.list.lazy.compactMap(name).first
    publication.language = metadata?["language"]?.list.lazy.compactMap(\.string).first
    publication.published = metadata?["published"]?.string
    publication.updated = metadata?["modified"]?.string.flatMap(Timestamp.date(from:))
    publication.summary = metadata?["description"]?.string
    publication.numberOfPages = metadata?["numberOfPages"]?.int
    publication.subjects = (metadata?["subject"]?.list ?? []).compactMap(subject)
    publication.series = (metadata?["belongsTo"]?["series"]?.list ?? []).compactMap(series)
    publication.links = links(value["links"])
    publication.images = links(value["images"])
    return publication
  }

  /// A contributor written as a name or an object, with the role of the key it's listed under,
  /// unless the object names its own.
  private func contributor(_ value: JSONValue, role: String?) -> OPDS.Contributor? {
    guard let name = name(value) else { return nil }
    return OPDS.Contributor(
      name: name,
      sortAs: value["sortAs"]?.string,
      identifier: value["identifier"]?.string,
      uri: firstHref(value["links"]),
      role: role.map { value["role"]?.string ?? $0 }
    )
  }

  private func subject(_ value: JSONValue) -> OPDS.Subject? {
    guard let name = name(value) else { return nil }
    return OPDS.Subject(name: name, code: value["code"]?.string, scheme: value["scheme"]?.string)
  }

  private func series(_ value: JSONValue) -> OPDS.Series? {
    guard let name = name(value) else { return nil }
    return OPDS.Series(name: name, position: value["position"]?.double, uri: firstHref(value["links"]))
  }

  private func links(_ value: JSONValue?) -> [OPDS.Link] {
    (value?.list ?? []).compactMap(link)
  }

  private func link(_ value: JSONValue) -> OPDS.Link? {
    guard let href = value["href"]?.string else { return nil }
    let properties = value["properties"]
    var link = OPDS.Link(href: href)
    link.rels = (value["rel"]?.list ?? []).compactMap(\.string)
    link.type = value["type"]?.string
    link.title = value["title"].flatMap(text)
    link.templated = value["templated"]?.bool ?? false
    link.height = value["height"]?.int
    link.width = value["width"]?.int
    link.count = properties?["numberOfItems"]?.int
    link.prices = (properties?["price"]?.list ?? []).compactMap(price)
    link.indirectAcquisitions = (properties?["indirectAcquisition"]?.list ?? []).compactMap(indirectAcquisition)
    link.pageStream = pageStream(properties)
    return link
  }

  private func price(_ value: JSONValue) -> OPDS.Price? {
    guard let currency = value["currency"]?.string, let amount = value["value"]?.decimal else { return nil }
    return OPDS.Price(currency: currency, value: amount)
  }

  private func indirectAcquisition(_ value: JSONValue) -> OPDS.IndirectAcquisition? {
    guard let type = value["type"]?.string else { return nil }
    let children = (value["child"]?.list ?? []).compactMap(indirectAcquisition)
    return OPDS.IndirectAcquisition(type: type, children: children)
  }

  /// Page streaming properties: "pse:count", "pse:lastRead", and "pse:lastReadDate".
  private func pageStream(_ properties: JSONValue?) -> OPDS.PageStream? {
    guard let count = properties?["pse:count"]?.int else { return nil }
    return OPDS.PageStream(
      count: count,
      lastRead: properties?["pse:lastRead"]?.int,
      lastReadDate: properties?["pse:lastReadDate"]?.string.flatMap(Timestamp.date(from:))
    )
  }

  private func title(_ metadata: JSONValue?) throws -> String {
    guard let title = metadata?["title"].flatMap(text) else { throw OPDS.ParseError.missingTitle }
    return title
  }

  /// A name written as a string, or as an object with a "name".
  private func name(_ value: JSONValue) -> String? {
    if case .object = value {
      return value["name"].flatMap(text)
    }
    return value.string
  }

  /// A string, or a language map's English value, or else the value of its first language in
  /// alphabetical order.
  private func text(_ value: JSONValue) -> String? {
    guard case .object(let languages) = value else { return value.string }
    return languages["en"]?.string ?? languages.keys.sorted().lazy.compactMap { languages[$0]?.string }.first
  }

  /// The href of the first link in a list of links.
  private func firstHref(_ value: JSONValue?) -> String? {
    value?.list.first?["href"]?.string
  }
}
