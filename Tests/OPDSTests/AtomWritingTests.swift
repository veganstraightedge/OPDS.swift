import Foundation
import Testing

@testable import OPDS

@Suite("Writing Atom") struct AtomWritingTests {
  private func written(_ feed: OPDS.Feed) -> String {
    String(decoding: feed.atom(), as: UTF8.self)
  }

  @Test func declaresEveryNamespace() {
    let xml = written(OPDS.Feed(identifier: "urn:x", title: "Feed"))
    for declaration in [
      #"xmlns="http://www.w3.org/2005/Atom""#, #"xmlns:opds="http://opds-spec.org/2010/catalog""#,
      #"xmlns:dcterms="http://purl.org/dc/terms/""#, #"xmlns:opensearch="http://a9.com/-/spec/opensearch/1.1/""#,
      #"xmlns:thr="http://purl.org/syndication/thread/1.0""#, #"xmlns:pse="http://vaemendis.net/opds-pse/ns""#,
      #"xmlns:opf="http://www.idpf.org/2007/opf""#, #"xmlns:schema="http://schema.org/""#,
    ] {
      #expect(xml.contains(declaration))
    }
  }

  @Test func writesTheSelfLinksHrefAsAMissingIdentifier() throws {
    let feed = OPDS.Feed(title: "Feed", links: [OPDS.Link(href: "/self.json", rels: ["self"])])
    #expect(try OPDS.Feed(atom: feed.atom()).identifier == "/self.json")
    #expect(try OPDS.Feed(atom: OPDS.Feed(title: "Feed").atom()).identifier == "Feed")
  }

  @Test func writesNoUpdatedElementWithoutADate() {
    #expect(!written(OPDS.Feed(identifier: "urn:x", title: "Feed")).contains("<updated"))
  }

  @Test func writesOPDS1AcquisitionRelations() throws {
    let book = OPDS.Publication(title: "Book", links: [OPDS.Link(href: "/book.epub", rels: ["download"])])
    let feed = try OPDS.Feed(atom: OPDS.Feed(title: "Feed", publications: [book]).atom())
    #expect(feed.publications.first?.links.first?.rels == [OPDS.Relation.openAccess])
  }

  @Test func writesNavigationLinksAsSubsectionEntries() throws {
    let updated = Date(timeIntervalSince1970: 1_263_117_671)
    let feed = OPDS.Feed(
      title: "Feed", updated: updated,
      navigation: [OPDS.Link(href: "/authors", type: OPDS.MediaType.navigationFeed, title: "Authors")])
    let xml = written(feed)
    #expect(xml.contains("<id>/authors</id>"))
    #expect(xml.contains("<updated>2010-01-10T10:01:11Z</updated>"))
    let read = try OPDS.Feed(atom: feed.atom())
    #expect(
      read.navigation == [
        OPDS.Link(href: "/authors", rels: ["subsection"], type: OPDS.MediaType.navigationFeed, title: "Authors")
      ])
  }

  @Test func flattensGroupsIntoEntriesWithCollectionLinks() throws {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/test-catalog-home.json"))
    let read = try OPDS.Feed(atom: feed.atom())
    #expect(read.groups.isEmpty)
    #expect(feed.publications.count == 2)
    #expect(read.publications.count == 10)
    #expect(read.navigation.count == 10)
    let collection = read.publications[2].links.last
    #expect(
      collection
        == OPDS.Link(href: "https://test.opds.io/2.0/publications.json", rels: ["collection"], title: "French Classics"))
  }

  @Test func writesFacetGroups() throws {
    let english = OPDS.Link(href: "/en", title: "English", isActiveFacet: true)
    let feed = OPDS.Feed(title: "Feed", facetGroups: [OPDS.FacetGroup(title: "Language", links: [english])])
    let read = try OPDS.Feed(atom: feed.atom())
    #expect(
      read.facetGroups == [
        OPDS.FacetGroup(
          title: "Language",
          links: [
            OPDS.Link(
              href: "/en", rels: [OPDS.Relation.facet], title: "English", facetGroup: "Language", isActiveFacet: true)
          ])
      ])
  }

  @Test(arguments: [
    "opds1/cops-recent-additions.xml", "opds1/feedbooks-search-verne.xml", "opds1/lanraragi-page-2.xml",
    "opds1/pse-spec-feed.xml",
  ])
  func roundTripsAFeed(fixture: String) throws {
    let feed = try OPDS.Feed(atom: Fixture.data(fixture))
    #expect(try OPDS.Feed(atom: feed.atom()) == feed)
  }

  @Test func roundTripsANavigationFeedGivingItsLinksTheSubsectionRelation() throws {
    var feed = try OPDS.Feed(atom: Fixture.data("opds1/cops-navigation.xml"))
    let read = try OPDS.Feed(atom: feed.atom())
    for index in feed.navigation.indices {
      feed.navigation[index].rels = ["subsection"]
    }
    #expect(read == feed)
  }

  @Test(arguments: ["opds1/feedbooks-entry.xml", "opds1/spec-buy-entry.xml", "opds1/lanraragi-entry.xml"])
  func roundTripsAnEntry(fixture: String) throws {
    let publication = try OPDS.Publication(atom: Fixture.data(fixture))
    #expect(try OPDS.Publication(atom: publication.atom()) == publication)
  }
}

@Suite("Writing Atom images") struct AtomImageWritingTests {
  @Test func writesImagesWithoutARelationAsCovers() throws {
    let images = [
      OPDS.Link(href: "/small.jpg", type: "image/jpeg"), OPDS.Link(href: "/thumbnail.jpg", rels: [OPDS.Relation.thumbnail]),
    ]
    let publication = OPDS.Publication(title: "Book", images: images)
    let read = try OPDS.Publication(atom: publication.atom())
    #expect(read.images.map(\.rels) == [[OPDS.Relation.image], [OPDS.Relation.thumbnail]])
    #expect(read.links.isEmpty)
  }
}
