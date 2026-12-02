import Foundation
import Testing

@testable import OPDS

@Suite("Reading either format") struct FormatSniffingTests {
  @Test func readsAtom() throws {
    let feed = try OPDS.Feed(data: Fixture.data("opds1/cops-navigation.xml"))
    #expect(feed.title == "COPS demo")
  }

  @Test func readsJSON() throws {
    let feed = try OPDS.Feed(data: Fixture.data("opds2/test-catalog-navigation.json"))
    #expect(feed.title == "OPDS 2.0 Test Navigation")
  }

  @Test func skipsAByteOrderMarkAndWhitespace() throws {
    let data = Data([0xEF, 0xBB, 0xBF]) + Data("\n  ".utf8) + (try Fixture.data("opds2/test-catalog-navigation.json"))
    #expect(try OPDS.Feed(data: data).title == "OPDS 2.0 Test Navigation")
  }

  @Test func refusesAnythingElse() {
    #expect(throws: OPDS.ParseError.unrecognizedFormat) {
      try OPDS.Feed(data: Data("title: nope".utf8))
    }
    #expect(throws: OPDS.ParseError.unrecognizedFormat) {
      try OPDS.Feed(data: Data())
    }
  }
}
