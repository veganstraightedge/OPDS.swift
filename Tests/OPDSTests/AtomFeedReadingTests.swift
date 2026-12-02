import Foundation
import Testing

@testable import OPDS

@Suite("Reading Atom feeds") struct AtomFeedReadingTests {
  @Test func readsTheFeedsMetadata() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/cops-navigation.xml"))
    #expect(feed.identifier == "cops:catalog")
    #expect(feed.title == "COPS demo")
    #expect(feed.updated == Timestamp.date(from: "2026-12-02T12:25:14Z"))
    #expect(feed.icon == "favicon.ico")
    #expect(feed.authors == [OPDS.Contributor(name: "Sébastien Lucas", uri: "http://blog.slucas.fr")])
  }

  @Test func readsTheFeedsLinks() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/cops-navigation.xml"))
    #expect(feed.links.count == 3)
    #expect(
      feed.startLink == OPDS.Link(href: "feed.php", rels: ["start"], type: OPDS.MediaType.navigationFeed, title: "Home"))
    #expect(feed.searchLink?.type == OPDS.MediaType.openSearchDescription)
  }

  @Test func readsEntriesWithoutAcquisitionLinksAsNavigation() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/cops-navigation.xml"))
    #expect(feed.kind == .navigation)
    #expect(feed.publications.isEmpty)
    #expect(feed.navigation.count == 8)
    #expect(
      feed.navigation.first == OPDS.Link(href: "feed.php?page=1", type: OPDS.MediaType.navigationFeed, title: "Authors"))
    #expect(feed.navigation.last?.title == "Recent additions")
  }

  @Test func readsSubtitles() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/lanraragi-page-2.xml"))
    #expect(feed.subtitle == "LANraragi Demo, running in Docker @ TVC-16")
  }

  @Test func refusesOtherXML() throws {
    #expect(throws: OPDS.ParseError.notAtom) {
      try OPDS.Feed(atom: Fixture.data("opensearch/cops.xml"))
    }
  }

  @Test func refusesAFeedWithoutATitle() {
    let xml = #"<feed xmlns="http://www.w3.org/2005/Atom"><id>x</id></feed>"#
    #expect(throws: OPDS.ParseError.missingTitle) {
      try OPDS.Feed(atom: Data(xml.utf8))
    }
  }
}
