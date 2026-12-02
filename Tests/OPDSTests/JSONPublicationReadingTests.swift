import Foundation
import Testing

@testable import OPDS

@Suite("Reading JSON publications") struct JSONPublicationReadingTests {
  private func publication(_ title: String) throws -> OPDS.Publication {
    let feed = try OPDS.Feed(json: Fixture.data("opds2/test-catalog-publications.json"))
    return try #require(feed.publications.first { $0.title == title })
  }

  @Test func readsAPublicationDocument() throws {
    let publication = try OPDS.Publication(json: Fixture.data("opds2/spec-publication.json"))
    #expect(publication.identifier == "urn:isbn:9780000000002")
    #expect(publication.title == "A Journey into the Center of the Earth")
    #expect(publication.language == "en")
    #expect(publication.publisher == "SciFi Publishing Inc.")
    #expect(publication.updated == Timestamp.date(from: "2016-02-22T11:31:38Z"))
    #expect(publication.summary?.hasPrefix("The story involves German professor Otto Lidenbrock") == true)
    #expect(publication.content == nil)
  }

  @Test func readsContributorObjects() throws {
    let publication = try OPDS.Publication(json: Fixture.data("opds2/spec-publication.json"))
    #expect(
      publication.authors == [
        OPDS.Contributor(
          name: "Jules Verne", sortAs: "Verne, Jules", identifier: "http://isni.org/isni/0000000121400562",
          uri: "/author/0000000121400562")
      ])
    #expect(publication.contributors == [OPDS.Contributor(name: "Frederick Amadeus Malleson", role: "translator")])
  }

  @Test func readsBelongsToSeries() throws {
    let publication = try OPDS.Publication(json: Fixture.data("opds2/spec-publication.json"))
    #expect(publication.series == [OPDS.Series(name: "The Extraordinary Voyages", position: 3, uri: "/series/167")])
  }

  @Test func readsPricesAndIndirectAcquisitions() throws {
    let publication = try OPDS.Publication(json: Fixture.data("opds2/spec-publication.json"))
    let buy = try #require(publication.acquisitionLinks.first)
    #expect(buy.rels == ["buy"])
    #expect(buy.prices == [OPDS.Price(currency: "USD", value: Decimal(string: "4.99")!)])
    #expect(buy.indirectAcquisitions == [OPDS.IndirectAcquisition(type: "application/epub+zip")])
  }

  @Test func readsImagesWithTheirSizes() throws {
    let publication = try OPDS.Publication(json: Fixture.data("opds2/spec-publication.json"))
    #expect(publication.images.count == 2)
    #expect(publication.images[0].height == 1400)
    #expect(publication.images[0].width == 800)
    #expect(publication.coverLink?.href == "http://example.org/cover.jpg")
  }

  @Test func readsTheEnglishTitleOfALanguageMap() throws {
    let publication = try publication("Title in multiple languages")
    #expect(publication.language == "fr")
  }

  @Test func readsAuthorsAsStringsOrObjects() throws {
    #expect(try publication("Voyage au centre de la Terre").authors == [OPDS.Contributor(name: "Jules Verne")])
    #expect(try publication("Multiple Authors").authors.map(\.name) == ["Jules Verne", "Second Author"])
    #expect(try publication("Multiple Authors Using Objects").authors.map(\.name) == ["Jules Verne", "Second Author"])
  }

  @Test func readsEveryContributorRole() throws {
    let contributors = try publication("All Contributors").contributors
    #expect(
      contributors.map(\.role) == [
        "translator", "editor", "artist", "illustrator", "letterer", "penciler", "colorist", "inker", "narrator", "sng",
      ])
    #expect(contributors.last?.name == "Janet Singer")
  }

  @Test func readsSubjectsAsStringsOrObjects() throws {
    #expect(try publication("Subject Using a Single String").subjects == [OPDS.Subject(name: "Science Fiction")])
    #expect(try publication("Subject Using an Array of Strings").subjects.map(\.name) == ["Fiction", "Science Fiction"])
    #expect(
      try publication("Voyage au centre de la Terre").subjects.first
        == OPDS.Subject(name: "Science Fiction", code: "FBFIC028000"))
  }

  @Test func readsSeriesAsStringsOrObjects() throws {
    #expect(
      try publication("Multiple Series as Strings").series == [
        OPDS.Series(name: "First Series"), OPDS.Series(name: "Second Series"),
      ])
    #expect(
      try publication("Multiple Series as Objects").series == [
        OPDS.Series(name: "Prequel Series", position: 0.2), OPDS.Series(name: "Full Series", position: 5),
      ])
  }

  @Test func readsSeveralRelations() throws {
    let sample = try publication("Sample").links.first
    #expect(sample?.rels == [OPDS.Relation.sample, "preview"])
    #expect(
      try publication("Subscribe").links.first?.prices == [OPDS.Price(currency: "EUR", value: Decimal(string: "4.99")!)])
  }
}
