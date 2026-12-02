import Foundation
import Testing

@testable import OPDS

@Suite("Reading JSON feeds") struct JSONFeedReadingTests {
  @Test func readsANavigationFeed() throws {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/test-catalog-navigation.json"))
    #expect(feed.title == "OPDS 2.0 Test Navigation")
    #expect(feed.identifier == nil)
    #expect(feed.kind == .navigation)
    #expect(
      feed.selfLink
        == OPDS.Link(href: "https://test.opds.io/2.0/navigation.json", rels: ["self"], type: OPDS.MediaType.opdsJSON))
    #expect(feed.navigation.count == 5)
    #expect(
      feed.navigation[0]
        == OPDS.Link(
          href: "https://test.opds.io/2.0/home.json", rels: [OPDS.Relation.sortPopular], type: OPDS.MediaType.opdsJSON,
          title: "Best Selling (Absolute URI)"))
    #expect(feed.navigation[2].rels.isEmpty)
  }

  @Test func readsGroups() throws {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/test-catalog-home.json"))
    #expect(feed.navigation.count == 8)
    #expect(feed.groups.map(\.title) == ["French Classics", "More Navigation", "English Classics"])
    #expect(feed.groups[0].numberOfItems == 5)
    #expect(feed.groups[0].links.first?.href == "https://test.opds.io/2.0/publications.json")
    #expect(feed.groups[0].publications.count == 5)
    #expect(feed.groups[1].navigation.map(\.title) == ["French Books", "English Books"])
    #expect(feed.groups[2].publications.map(\.title) == ["Moby-Dick", "Romeo and Juliet", "Jane Eyre"])
  }

  @Test func readsFeedbooksGroups() throws {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/feedbooks-catalog.json"))
    #expect(feed.groups.map(\.title) == ["New & noteworthy", "Featured picks"])
    #expect(feed.groups.map(\.numberOfItems) == [2, 0])
    let publication = try #require(feed.groups[0].publications.first)
    #expect(publication.title == "Disloyal: A Memoir")
    #expect(
      publication.authors.first?.uri == "https://catalog.feedbooks.com/browse/recent.json?author_ids=39380&languages=en")
    #expect(publication.publisher == "Skyhorse")
    #expect(
      publication.subjects.first
        == OPDS.Subject(name: "Nonfiction", code: "FBNFC000000", scheme: "http://www.feedbooks.com/categories"))
    #expect(publication.updated == Timestamp.date(from: "2026-12-02T11:09:49Z"))
    #expect(publication.published == "2020-09-08T00:00:00+02:00")
    #expect(publication.numberOfPages == 432)
  }

  @Test func readsFacetsAndPaging() throws {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/feedbooks-search-verne.json"))
    #expect(feed.numberOfItems == 3853)
    #expect(feed.itemsPerPage == 50)
    #expect(feed.currentPage == 1)
    #expect(feed.publications.count == 50)
    #expect(feed.facetGroups.map(\.title) == ["Sort", "Language"])
    #expect(feed.facetGroups[1].links.filter(\.isActiveFacet).map(\.title) == ["English"])
    #expect(feed.nextLink?.href == "https://catalog.feedbooks.com/search.json?page=2&query=verne")
  }

  @Test func expandsTheTemplatedSearchLink() throws {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/feedbooks-search-verne.json"))
    let search = try #require(feed.searchLink)
    #expect(search.templated)
    #expect(search.expand(["query": "jules verne"]) == "https://catalog.feedbooks.com/search.json?query=jules%20verne")
  }

  @Test func readsSeriesPositionsWrittenAsText() throws {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/feedbooks-search-verne.json"))
    let publication = try #require(feed.publications.first { $0.title == "Broken Bond" })
    #expect(
      publication.series == [
        OPDS.Series(name: "Carrie Verne", position: 3, uri: "https://catalog.feedbooks.com/series/177192.json?languages=en")
      ])
  }

  @Test func readsNarratorsAsContributors() throws {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/feedbooks-search-verne.json"))
    let publication = try #require(feed.publications.first { $0.title == "On the Verge of the Verb" })
    #expect(publication.contributors.map(\.role) == ["narrator"])
    #expect(publication.contributors.first?.name == "Gabriel Meyer")
  }

  @Test func refusesAFeedWithoutATitle() {
    #expect(throws: OPDS.ParseError.missingTitle) {
      try OPDS.Feed(json: Data(#"{"metadata": {}, "links": []}"#.utf8))
    }
  }

  @Test func refusesWhatIsntAJSONObject() {
    #expect(throws: OPDS.ParseError.notJSON) {
      try OPDS.Feed(json: Data("[1, 2]".utf8))
    }
    #expect(throws: OPDS.ParseError.notJSON) {
      try OPDS.Feed(json: Data("<feed/>".utf8))
    }
  }
}
