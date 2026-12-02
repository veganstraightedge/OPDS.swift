//
// JSONWriter.swift
// OPDS
//

import Foundation

/// Writes OPDS 2.0 feeds and publications.
///
/// Blank values aren't written: OPDS 2.0's metadata shouldn't hold any.
struct JSONWriter {
  func feed(_ feed: OPDS.Feed) throws -> Data {
    var metadata: [String: JSONValue] = ["title": .string(feed.title)]
    metadata["subtitle"] = Self.text(feed.subtitle)
    metadata["modified"] = Self.date(feed.updated)
    metadata["numberOfItems"] = Self.number(feed.numberOfItems)
    metadata["itemsPerPage"] = Self.number(feed.itemsPerPage)
    metadata["currentPage"] = Self.number(feed.currentPage)

    var object: [String: JSONValue] = ["metadata": .object(metadata)]
    object["links"] = Self.array(feed.links.map(link))
    object["navigation"] = Self.array(feed.navigation.map(link))
    object["publications"] = Self.array(feed.publications.map(publication))
    object["groups"] = Self.array(feed.groups.map(group))
    object["facets"] = Self.array(feed.facetGroups.map(facetGroup))
    return try Self.encoded(.object(object))
  }

  func publication(_ publication: OPDS.Publication) throws -> Data {
    try Self.encoded(self.publication(publication))
  }

  private func group(_ group: OPDS.Group) -> JSONValue {
    var metadata: [String: JSONValue] = ["title": .string(group.title)]
    metadata["numberOfItems"] = Self.number(group.numberOfItems)
    var object: [String: JSONValue] = ["metadata": .object(metadata)]
    object["links"] = Self.array(group.links.map(link))
    object["navigation"] = Self.array(group.navigation.map(link))
    object["publications"] = Self.array(group.publications.map(publication))
    return .object(object)
  }

  /// A facet group, whose active facet has the "self" relation, and whose links don't need OPDS
  /// 1.2's facet relation or group.
  private func facetGroup(_ group: OPDS.FacetGroup) -> JSONValue {
    let facets = group.links.map { facet in
      var link = facet
      link.rels.removeAll { $0 == OPDS.Relation.facet }
      if link.isActiveFacet, !link.has(rel: "self") {
        link.rels.append("self")
      }
      link.facetGroup = nil
      return self.link(link)
    }
    var object: [String: JSONValue] = ["metadata": .object(["title": .string(group.title)])]
    object["links"] = Self.array(facets)
    return .object(object)
  }

  private func publication(_ publication: OPDS.Publication) -> JSONValue {
    var metadata: [String: JSONValue] = ["title": .string(publication.title)]
    metadata["identifier"] = Self.text(publication.identifier)
    metadata["subtitle"] = Self.text(publication.subtitle)
    metadata["author"] = Self.oneOrMore(publication.authors.map(contributor))
    for (role, contributors) in contributorsByRole(publication.contributors) {
      metadata[role] = Self.oneOrMore(contributors)
    }
    metadata["publisher"] = Self.text(publication.publisher)
    metadata["language"] = Self.text(publication.language)
    metadata["published"] = Self.text(publication.published)
    metadata["modified"] = Self.date(publication.updated)
    metadata["description"] = Self.text(publication.summary ?? publication.content)
    metadata["numberOfPages"] = Self.number(publication.numberOfPages)
    metadata["subject"] = Self.oneOrMore(publication.subjects.map(subject))
    if let series = Self.oneOrMore(publication.series.map(series)) {
      metadata["belongsTo"] = .object(["series": series])
    }

    var object: [String: JSONValue] = ["metadata": .object(metadata)]
    object["links"] = Self.array(publication.links.map(link))
    object["images"] = Self.array(publication.images.map(link))
    return .object(object)
  }

  /// Contributors listed under the key for their role, in the order of `JSONReader.contributorRoles`.
  ///
  /// Those whose role OPDS 2.0 has no key for are listed under "contributor", keeping their role;
  /// so are those with no role.
  private func contributorsByRole(_ contributors: [OPDS.Contributor]) -> [(String, [JSONValue])] {
    JSONReader.contributorRoles.map { key in
      let listed = contributors.filter { contributor in
        let role = contributor.role ?? "contributor"
        return role == key || (key == "contributor" && !JSONReader.contributorRoles.contains(role))
      }
      return (
        key,
        listed.map { contributor in
          var unlisted = contributor
          if contributor.role == key {
            unlisted.role = nil
          }
          return self.contributor(unlisted)
        }
      )
    }
  }

  /// A contributor's name, or an object when there's more to say.
  private func contributor(_ contributor: OPDS.Contributor) -> JSONValue {
    var object: [String: JSONValue] = ["name": .string(contributor.name)]
    object["sortAs"] = Self.text(contributor.sortAs)
    object["identifier"] = Self.text(contributor.identifier)
    object["links"] = contributor.uri.map { .array([.object(["href": .string($0)])]) }
    object["role"] = Self.text(contributor.role)
    return object.count == 1 ? .string(contributor.name) : .object(object)
  }

  /// A subject's name, or an object when it has a code or scheme.
  private func subject(_ subject: OPDS.Subject) -> JSONValue {
    var object: [String: JSONValue] = ["name": .string(subject.name)]
    object["code"] = Self.text(subject.code)
    object["scheme"] = Self.text(subject.scheme)
    return object.count == 1 ? .string(subject.name) : .object(object)
  }

  private func series(_ series: OPDS.Series) -> JSONValue {
    var object: [String: JSONValue] = ["name": .string(series.name)]
    object["position"] = series.position.flatMap { Decimal(string: String($0)) }.map(JSONValue.number)
    object["links"] = series.uri.map { .array([.object(["href": .string($0)])]) }
    return .object(object)
  }

  /// A Link Object, with its relations in OPDS 2.0's form; a page streaming link is templated.
  private func link(_ link: OPDS.Link) -> JSONValue {
    var object: [String: JSONValue] = ["href": .string(link.href)]
    var rels: [String] = []
    for rel in link.rels.map(OPDS.Relation.opds2) where !rels.contains(rel) {
      rels.append(rel)
    }
    object["rel"] = Self.oneOrMore(rels.map(JSONValue.string))
    object["type"] = Self.text(link.type)
    object["title"] = Self.text(link.title)
    if link.templated || link.pageStream != nil {
      object["templated"] = .bool(true)
    }
    object["height"] = Self.number(link.height)
    object["width"] = Self.number(link.width)

    var properties: [String: JSONValue] = [:]
    properties["numberOfItems"] = Self.number(link.count)
    if let price = link.prices.first {
      properties["price"] = .object(["currency": .string(price.currency), "value": .number(price.value)])
    }
    properties["indirectAcquisition"] = Self.array(link.indirectAcquisitions.map(indirectAcquisition))
    if let pageStream = link.pageStream {
      properties["pse:count"] = Self.number(pageStream.count)
      properties["pse:lastRead"] = Self.number(pageStream.lastRead)
      properties["pse:lastReadDate"] = Self.date(pageStream.lastReadDate)
    }
    if !properties.isEmpty {
      object["properties"] = .object(properties)
    }
    return .object(object)
  }

  private func indirectAcquisition(_ indirectAcquisition: OPDS.IndirectAcquisition) -> JSONValue {
    var object: [String: JSONValue] = ["type": .string(indirectAcquisition.type)]
    object["child"] = Self.array(indirectAcquisition.children.map(self.indirectAcquisition))
    return .object(object)
  }

  /// `nil` for no values, the value itself for one, and an array for several.
  private static func oneOrMore(_ values: [JSONValue]) -> JSONValue? {
    switch values.count {
    case 0: nil
    case 1: values[0]
    default: .array(values)
    }
  }

  /// `nil` for no values, else an array.
  private static func array(_ values: [JSONValue]) -> JSONValue? {
    values.isEmpty ? nil : .array(values)
  }

  /// `nil` for no text or blank text.
  private static func text(_ text: String?) -> JSONValue? {
    ParsedElement.nonBlank(text).map(JSONValue.string)
  }

  private static func number(_ number: Int?) -> JSONValue? {
    number.map { .number(Decimal($0)) }
  }

  private static func date(_ date: Date?) -> JSONValue? {
    date.map { .string(Timestamp.string(from: $0)) }
  }

  private static func encoded(_ value: JSONValue) throws -> Data {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
    return try encoder.encode(value)
  }
}
