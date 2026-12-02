import Foundation
import Testing

@testable import OPDS

@Suite("Reading Atom facets and paging") struct AtomFacetReadingTests {
  @Test func groupsFacetsByFacetGroupInDocumentOrder() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/feedbooks-search-verne.xml"))
    #expect(feed.facetGroups.map(\.title) == ["Sort", "Language"])
    #expect(feed.facetGroups.map(\.links.count) == [5, 6])
    #expect(feed.facetGroups[0].links[4].title == "New & noteworthy")
  }

  @Test func keepsFacetsOutOfTheFeedsLinks() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/feedbooks-search-verne.xml"))
    #expect(feed.links.map(\.rel) == ["self", "start", "search", "next"])
  }

  @Test func readsTheActiveFacet() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/feedbooks-search-verne.xml"))
    let active = feed.facetGroups.flatMap(\.links).filter(\.isActiveFacet)
    #expect(active.map(\.title) == ["English"])
    #expect(active.first?.facetGroup == "Language")
    #expect(active.first?.rels == [OPDS.Relation.facet])
  }

  @Test func readsFacetCounts() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/lanraragi-page-2.xml"))
    let categories = try #require(feed.facetGroups.first)
    #expect(categories.title == "Categories")
    #expect(categories.links.map(\.count) == [nil, 2, nil, nil, 2, nil])
    #expect(categories.links.first?.isActiveFacet == true)
  }

  @Test func putsFacetsWithoutAGroupInAnUntitledGroup() throws {
    let xml = """
      <feed xmlns="http://www.w3.org/2005/Atom"><title>Feed</title>
      <link rel="http://opds-spec.org/facet" href="/a" title="A"/></feed>
      """
    let feed = try OPDS.Feed(atom: Data(xml.utf8))
    #expect(
      feed.facetGroups == [
        OPDS.FacetGroup(title: "", links: [OPDS.Link(href: "/a", rels: [OPDS.Relation.facet], title: "A")])
      ])
  }

  @Test func readsOpenSearchPaging() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/feedbooks-search-verne.xml"))
    #expect(feed.numberOfItems == 3853)
    #expect(feed.itemsPerPage == 50)
    #expect(feed.startIndex == 1)
    #expect(feed.currentPage == nil)
    #expect(feed.nextLink?.href == "https://catalog.feedbooks.com/search.atom?page=2&query=verne")
  }
}
