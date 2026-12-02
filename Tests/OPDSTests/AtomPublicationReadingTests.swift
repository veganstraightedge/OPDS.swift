import Foundation
import Testing

@testable import OPDS

@Suite("Reading Atom publications") struct AtomPublicationReadingTests {
  private func alice() throws -> OPDS.Publication {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/cops-recent-additions.xml"))
    return try #require(feed.publications.first)
  }

  @Test func readsEntriesWithAcquisitionLinksAsPublications() throws {
    let feed = try OPDS.Feed(atom: Fixture.data("opds1/cops-recent-additions.xml"))
    #expect(feed.kind == .acquisition)
    #expect(feed.publications.count == 14)
    #expect(feed.navigation.isEmpty)
  }

  @Test func readsAPublicationsMetadata() throws {
    let publication = try alice()
    #expect(publication.identifier == "urn:uuid:d74fec58-06bc-4ba8-b8b4-24a91a58e6f9")
    #expect(publication.title == "Alice's Adventures in Wonderland")
    #expect(publication.authors == [OPDS.Contributor(name: "Lewis Carroll", uri: "feed.php?page=3&id=3")])
    #expect(publication.language == "English")
    #expect(publication.published == "1897-04-10")
    #expect(publication.updated == Timestamp.date(from: "2026-12-02T12:25:25Z"))
  }

  @Test func readsTheTextOfHTMLContent() throws {
    let content = try #require(try alice().content)
    #expect(content.hasPrefix("Alice's Adventures in Wonderland (1865) is a novel"))
    #expect(!content.contains("<p"))
  }

  @Test func readsCategoriesAsSubjects() throws {
    let publication = try alice()
    #expect(publication.subjects.map(\.name) == ["Fantasy", "Fiction", "Juvenile"])
    #expect(publication.subjects.first?.code == "Fantasy")
  }

  @Test func keepsCoversApartFromOtherLinks() throws {
    let publication = try alice()
    #expect(publication.images.map(\.rel) == [OPDS.Relation.image, OPDS.Relation.thumbnail])
    #expect(publication.coverLink?.href == "fetch.php?id=17")
    #expect(publication.links.count == 4)
    #expect(publication.acquisitionLinks.map(\.title) == ["MOBI", "PDF", "EPUB"])
    #expect(publication.links.last?.rel == "related")
  }
}
