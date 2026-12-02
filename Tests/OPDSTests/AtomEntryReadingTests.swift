import Foundation
import Testing

@testable import OPDS

@Suite("Reading Atom entry documents") struct AtomEntryReadingTests {
  @Test func readsAnEntryDocument() throws {
    let publication = try OPDS.Publication(atom: Fixture.data("opds1/feedbooks-entry.xml"))
    #expect(publication.identifier == "https://www.feedbooks.com/item/7021492")
    #expect(publication.title == "Broken Bond")
    #expect(publication.publisher == "Clipper Audiobooks")
    #expect(publication.language == "en")
    #expect(publication.published == "2025-06-30")
    #expect(publication.updated == Timestamp.date(from: "2026-09-11T09:35:26Z"))
    #expect(publication.summary?.hasPrefix("Bonds are tested") == true)
    #expect(publication.content?.hasPrefix("<p>Bonds are tested") == true)
  }

  @Test func readsContributorsWithTheirRoles() throws {
    let publication = try OPDS.Publication(atom: Fixture.data("opds1/feedbooks-entry.xml"))
    let uri = "https://catalog.feedbooks.com/browse/recent.atom?contributor_ids=1497477&languages=en"
    #expect(publication.authors.map(\.name) == ["Kerry Barnes"])
    #expect(
      publication.contributors == [
        OPDS.Contributor(name: "Annie Aldington", uri: uri, role: "nrt"),
        OPDS.Contributor(name: "Annie Aldington", uri: uri),
      ])
  }

  @Test func readsSchemaOrgSeries() throws {
    let publication = try OPDS.Publication(atom: Fixture.data("opds1/feedbooks-entry.xml"))
    #expect(
      publication.series == [
        OPDS.Series(name: "Carrie Verne", position: 3, uri: "https://catalog.feedbooks.com/series/177192")
      ])
  }

  @Test func readsCategoriesWithSchemes() throws {
    let publication = try OPDS.Publication(atom: Fixture.data("opds1/feedbooks-entry.xml"))
    #expect(publication.subjects.count == 4)
    #expect(
      publication.subjects[1]
        == OPDS.Subject(name: "Mystery & detective", code: "FBFIC022000", scheme: "http://www.feedbooks.com/categories"))
  }

  @Test func readsPricesAndIndirectAcquisitions() throws {
    let publication = try OPDS.Publication(atom: Fixture.data("opds1/spec-buy-entry.xml"))
    let buys = publication.acquisitionLinks
    #expect(buys.count == 2)
    #expect(buys[0].prices == [OPDS.Price(currency: "USD", value: Decimal(string: "1.99")!)])
    #expect(buys[0].indirectAcquisitions == [OPDS.IndirectAcquisition(type: "audio/mpeg")])
    #expect(buys[1].prices == [OPDS.Price(currency: "EUR", value: Decimal(string: "10.99")!)])
    #expect(buys[1].indirectAcquisitions.first?.type == "application/zip")
    #expect(
      buys[1].indirectAcquisitions.first?.children.map(\.type) == [
        "application/epub+zip", "application/pdf", "application/x-mobipocket-ebook",
      ])
  }

  @Test func readsDCTermsUnderAnyPrefix() throws {
    let publication = try OPDS.Publication(atom: Fixture.data("opds1/spec-buy-entry.xml"))
    #expect(publication.language == "en")
    #expect(publication.published == "1917")
    #expect(
      publication.subjects == [
        OPDS.Subject(
          name: "FICTION / Men's Adventure", code: "FIC020000",
          scheme: "http://www.bisg.org/standards/bisac_subject/index.html")
      ])
  }

  @Test func leavesBlankValuesOut() throws {
    let publication = try OPDS.Publication(atom: Fixture.data("opds1/lanraragi-entry.xml"))
    #expect(publication.authors.isEmpty)
    #expect(publication.language == nil)
    #expect(publication.publisher == nil)
    #expect(publication.published == "2026-07-13T21:11:12Z")
    #expect(publication.pageStreamLink?.pageStream == OPDS.PageStream(count: 10))
    #expect(
      publication.links.map(\.rel) == ["start", "self", OPDS.Relation.acquisition, OPDS.Relation.pageStream, "alternate"])
  }

  @Test func refusesAFeed() throws {
    #expect(throws: OPDS.ParseError.notAtom) {
      try OPDS.Publication(atom: Fixture.data("opds1/pse-spec-feed.xml"))
    }
  }
}
