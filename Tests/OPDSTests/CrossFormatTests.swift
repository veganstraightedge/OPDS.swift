import Foundation
import Testing

@testable import OPDS

/// Reading a feed in one format, writing it in the other, and reading that back keeps what both
/// formats can say.
@Suite("Converting between formats") struct CrossFormatTests {
  /// What survives Atom to JSON: OPDS 2.0's relations, one description, and a role for everyone.
  private func atomInJSON(_ publication: OPDS.Publication) -> OPDS.Publication {
    var expected = publication.inOPDS2Form
    expected.summary = publication.summary ?? publication.content
    expected.content = nil
    for index in expected.contributors.indices where expected.contributors[index].role == nil {
      expected.contributors[index].role = "contributor"
    }
    return expected
  }

  /// What survives JSON to Atom: OPDS 1.2's relations, Atom's contributors, covers, and categories.
  private func jsonInAtom(_ publication: OPDS.Publication) -> OPDS.Publication {
    var expected = publication
    expected.numberOfPages = nil
    expected.authors = publication.authors.map { OPDS.Contributor(name: $0.name, uri: $0.uri, role: $0.role) }
    expected.contributors = publication.contributors.map { OPDS.Contributor(name: $0.name, uri: $0.uri, role: $0.role) }
    expected.subjects = publication.subjects.map { OPDS.Subject(name: $0.name, code: $0.code ?? $0.name, scheme: $0.scheme) }
    expected.links = publication.links.map(inAtom)
    expected.images = publication.images.map { image in
      var cover = inAtom(image)
      cover.rels = cover.rels.isEmpty ? [OPDS.Relation.image] : cover.rels
      return cover
    }
    return expected
  }

  /// A link as Atom keeps it: one relation, in OPDS 1.2's form, with no size or templating.
  private func inAtom(_ link: OPDS.Link) -> OPDS.Link {
    var expected = link
    expected.rels = link.rel.map { [OPDS.Relation.opds1($0)] } ?? []
    expected.height = nil
    expected.width = nil
    expected.templated = link.pageStream != nil
    expected.prices = Array(link.prices.prefix(1))
    return expected
  }

  @Test(arguments: [
    "opds1/cops-recent-additions.xml", "opds1/feedbooks-search-verne.xml", "opds1/lanraragi-page-2.xml",
    "opds1/pse-spec-feed.xml",
  ])
  func convertsAtomFeedsToJSON(fixture: String) throws {
    let atom = try OPDS.Feed(atom: Fixture.data(fixture))
    let json = try OPDS.Feed(json: atom.json())
    #expect(json.title == atom.title)
    #expect(json.subtitle == atom.subtitle)
    #expect(json.updated == atom.updated)
    #expect(json.links == atom.links.map(\.inOPDS2Form))
    #expect(json.numberOfItems == atom.numberOfItems)
    #expect(json.itemsPerPage == atom.itemsPerPage)
    #expect(json.facetGroups.map(\.title) == atom.facetGroups.map(\.title))
    #expect(json.publications == atom.publications.map(atomInJSON))
  }

  @Test func convertsAnAtomNavigationFeedToJSON() throws {
    let atom = try OPDS.Feed(atom: Fixture.data("opds1/cops-navigation.xml"))
    let json = try OPDS.Feed(json: atom.json())
    #expect(json.navigation == atom.navigation)
    #expect(json.kind == .navigation)
  }

  @Test(arguments: ["opds1/feedbooks-entry.xml", "opds1/spec-buy-entry.xml", "opds1/lanraragi-entry.xml"])
  func convertsAtomEntriesToJSON(fixture: String) throws {
    let atom = try OPDS.Publication(atom: Fixture.data(fixture))
    let json = try OPDS.Publication(json: atom.json())
    var expected = atomInJSON(atom)
    for index in expected.links.indices {
      expected.links[index].prices = Array(expected.links[index].prices.prefix(1))
    }
    #expect(json == expected)
  }

  @Test(arguments: [
    "opds2/test-catalog-publications.json", "opds2/feedbooks-search-verne.json", "opds2/feedbooks-catalog.json",
  ])
  func convertsJSONPublicationsToAtom(fixture: String) throws {
    let json = try OPDS.Feed(json: Fixture.data(fixture))
    let atom = try OPDS.Feed(atom: json.atom())
    // An Atom entry without an acquisition or page streaming link is read as navigation.
    let acquirable = json.publications.filter { publication in
      !publication.acquisitionLinks.isEmpty || publication.pageStreamLink != nil
    }
    #expect(atom.title == json.title)
    #expect(atom.numberOfItems == json.numberOfItems)
    #expect(Array(atom.publications.prefix(acquirable.count)) == acquirable.map(jsonInAtom))
  }

  @Test func convertsAJSONNavigationFeedToAtom() throws {
    let json = try OPDS.Feed(json: Fixture.data("opds2/test-catalog-navigation.json"))
    let atom = try OPDS.Feed(atom: json.atom())
    #expect(atom.navigation.map(\.href) == json.navigation.map(\.href))
    #expect(atom.navigation.map(\.title) == json.navigation.map(\.title))
    #expect(atom.navigation.map(\.rels) == json.navigation.map { $0.rels.isEmpty ? ["subsection"] : $0.rels })
  }

  @Test func convertsAJSONPublicationToAtom() throws {
    let json = try OPDS.Publication(json: Fixture.data("opds2/spec-publication.json"))
    let atom = try OPDS.Publication(atom: json.atom())
    #expect(atom == jsonInAtom(json))
  }
}
