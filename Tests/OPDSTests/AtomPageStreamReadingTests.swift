import Foundation
import Testing

@testable import OPDS

@Suite("Reading Atom page streaming links") struct AtomPageStreamReadingTests {
  @Test func readsThePageStreamingExtension() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/pse-spec-feed.xml"))
    let stream = try #require(feed.publications.first?.pageStreamLink)
    #expect(stream.type == "image/jpeg")
    #expect(stream.templated)
    #expect(
      stream.pageStream
        == OPDS.PageStream(count: 35, lastRead: 10, lastReadDate: Timestamp.date(from: "2010-01-10T10:01:11Z")))
    #expect(stream.pageHref(pageNumber: 0, maxWidth: 1080) == "/opds-comics/stream/1217?page=0&width=1080")
  }

  @Test func readsLANraragisEncodedBraces() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/lanraragi-page-2.xml"))
    let publication = try #require(feed.publications.first { $0.title == "Fate GO MEMO 3" })
    let stream = try #require(publication.pageStreamLink)
    #expect(stream.pageStream == OPDS.PageStream(count: 30, lastRead: 21))
    #expect(stream.pageHref(pageNumber: 5) == "/api/opds/fa74bc15e7dd2b6ec0dc2e10cc7cd4942867318a/pse?page=5")
  }

  @Test func leavesBlankDublinCoreOut() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/lanraragi-page-2.xml"))
    let publication = try #require(feed.publications.first { $0.title == "Fate GO MEMO 3" })
    #expect(publication.language == nil)
    #expect(publication.publisher == "wadamemo")
    #expect(publication.published == "C95")
  }
}
