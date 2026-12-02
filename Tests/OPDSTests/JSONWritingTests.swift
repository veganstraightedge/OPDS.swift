import Foundation
import Testing

@testable import OPDS

@Suite("Writing JSON") struct JSONWritingTests {
  private func object(_ data: Data) throws -> [String: Any] {
    try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
  }

  @Test(arguments: [
    "opds2/test-catalog-home.json", "opds2/test-catalog-navigation.json", "opds2/test-catalog-publications.json",
    "opds2/feedbooks-catalog.json", "opds2/feedbooks-search-verne.json",
  ])
  func roundTripsAFeed(fixture: String) throws {
    let feed = try OPDS.Feed(json: Fixture.data(fixture))
    #expect(try OPDS.Feed(json: feed.json()) == feed.inOPDS2Form)
  }

  @Test func roundTripsAPublication() throws {
    let publication = try OPDS.Publication(json: Fixture.data("opds2/spec-publication.json"))
    #expect(try OPDS.Publication(json: publication.json()) == publication)
  }

  @Test func writesSortedPrettyJSONWithoutEscapedSlashes() throws {
    let feed = OPDS.Feed(
      title: "Feed", links: [OPDS.Link(href: "https://example.com/feed.json", rels: ["self"], type: OPDS.MediaType.opdsJSON)]
    )
    let json = String(decoding: try feed.json(), as: UTF8.self)
    #expect(json.contains("\"href\" : \"https://example.com/feed.json\""))
    #expect(json.firstRange(of: "\"links\"")!.lowerBound < json.firstRange(of: "\"metadata\"")!.lowerBound)
  }

  @Test func writesOneRelationAsAStringAndSeveralAsAnArray() throws {
    let links = [
      OPDS.Link(href: "/a", rels: [OPDS.Relation.openAccess]), OPDS.Link(href: "/b", rels: ["self", "first"]),
      OPDS.Link(href: "/c"),
    ]
    let written = try object(OPDS.Feed(title: "Feed", links: links).json())
    let rels = try #require(written["links"] as? [[String: Any]]).map { $0["rel"] }
    #expect(rels[0] as? String == "download")
    #expect(rels[1] as? [String] == ["self", "first"])
    #expect(rels[2] == nil)
  }

  @Test func leavesBlankValuesOut() throws {
    let written = try object(OPDS.Publication(title: "Book", summary: nil, links: [OPDS.Link(href: "/book.epub")]).json())
    #expect(Set(written.keys) == ["metadata", "links"])
    #expect(try #require(written["metadata"] as? [String: Any]).keys.sorted() == ["title"])
    #expect(try #require((written["links"] as? [[String: Any]])?.first).keys.sorted() == ["href"])
  }

  @Test func writesContributorsByRole() throws {
    let publication = OPDS.Publication(
      title: "Book",
      authors: [OPDS.Contributor(name: "Jules Verne", sortAs: "Verne, Jules", uri: "/verne")],
      contributors: [
        OPDS.Contributor(name: "Frederick Amadeus Malleson", role: "translator"),
        OPDS.Contributor(name: "Annie Aldington", role: "nrt"),
        OPDS.Contributor(name: "Someone"),
      ]
    )
    let metadata = try #require(try object(publication.json())["metadata"] as? [String: Any])
    let author = try #require(metadata["author"] as? [String: Any])
    #expect(author["name"] as? String == "Jules Verne")
    #expect(author["sortAs"] as? String == "Verne, Jules")
    #expect((author["links"] as? [[String: String]])?.first?["href"] == "/verne")
    #expect(metadata["translator"] as? String == "Frederick Amadeus Malleson")
    let contributors = try #require(metadata["contributor"] as? [Any])
    #expect((contributors[0] as? [String: String]) == ["name": "Annie Aldington", "role": "nrt"])
    #expect(contributors[1] as? String == "Someone")
  }

  @Test func writesTheDescriptionFromTheSummaryOrElseTheContent() throws {
    let summarized = try object(OPDS.Publication(title: "A", summary: "Short", content: "Long").json())
    #expect((summarized["metadata"] as? [String: Any])?["description"] as? String == "Short")
    let described = try object(OPDS.Publication(title: "B", content: "Long").json())
    #expect((described["metadata"] as? [String: Any])?["description"] as? String == "Long")
  }

  @Test func writesPageStreamingProperties() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/pse-spec-feed.xml"))
    let publication = try #require(feed.publications.first)
    let written = try object(publication.json())
    let stream = try #require((written["links"] as? [[String: Any]])?.last)
    #expect(stream["rel"] as? String == OPDS.Relation.pageStream)
    #expect(stream["templated"] as? Bool == true)
    let properties = try #require(stream["properties"] as? [String: Any])
    #expect(properties["pse:count"] as? Int == 35)
    #expect(properties["pse:lastRead"] as? Int == 10)
    #expect(properties["pse:lastReadDate"] as? String == "2010-01-10T10:01:11Z")
    #expect(try OPDS.Publication(json: publication.json()).pageStreamLink == publication.pageStreamLink)
  }

  @Test func writesActiveFacetsWithTheSelfRelation() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/feedbooks-search-verne.xml"))
    let read = try OPDS.Feed(json: feed.json())
    let languages = try #require(read.facetGroups.last)
    #expect(languages.title == "Language")
    #expect(languages.links.filter(\.isActiveFacet).map(\.title) == ["English"])
    #expect(languages.links.first { $0.isActiveFacet }?.rels == ["self"])
    #expect(languages.links.first?.rels == [])
  }
}
