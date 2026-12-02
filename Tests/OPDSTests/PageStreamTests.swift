import Foundation
import Testing

@testable import OPDS

@Suite("Page streaming") struct PageStreamTests {
  private func link(_ href: String) -> OPDS.Link {
    OPDS.Link(href: href, rels: [OPDS.Relation.pageStream], pageStream: OPDS.PageStream(count: 35))
  }

  @Test func fillsInThePageNumberAndMaxWidth() {
    let stream = link("/stream/1217?page={pageNumber}&width={maxWidth}")
    #expect(stream.pageHref(pageNumber: 0, maxWidth: 800) == "/stream/1217?page=0&width=800")
  }

  @Test func leavesTheMaxWidthBlankWhenThereIsNone() {
    let stream = link("/stream/1217?page={pageNumber}&width={maxWidth}")
    #expect(stream.pageHref(pageNumber: 3) == "/stream/1217?page=3&width=")
  }

  @Test func fillsInPercentEncodedBraces() {
    #expect(link("/pse?page=%7BpageNumber%7D").pageHref(pageNumber: 2) == "/pse?page=2")
    #expect(link("/pse?page=%7bpageNumber%7d&w=%7BmaxWidth%7d").pageHref(pageNumber: 2, maxWidth: 9) == "/pse?page=2&w=9")
  }

  @Test func makesAPageURL() {
    let stream = link("https://example.com/pse?page={pageNumber}")
    #expect(stream.pageURL(pageNumber: 4) == URL(string: "https://example.com/pse?page=4"))
  }

  @Test func holdsWhereReadingLeftOff() {
    let read = OPDS.PageStream(count: 35, lastRead: 10, lastReadDate: Date(timeIntervalSince1970: 0))
    #expect(read.lastRead == 10)
  }
}
