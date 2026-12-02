import Testing

@testable import OPDS

@Suite("MediaType") struct MediaTypeTests {
  @Test func namesTheFeedTypes() {
    #expect(OPDS.MediaType.navigationFeed == "application/atom+xml;profile=opds-catalog;kind=navigation")
    #expect(OPDS.MediaType.acquisitionFeed == "application/atom+xml;profile=opds-catalog;kind=acquisition")
    #expect(OPDS.MediaType.entry == "application/atom+xml;type=entry;profile=opds-catalog")
  }

  @Test func namesTheOtherTypes() {
    #expect(OPDS.MediaType.openSearchDescription == "application/opensearchdescription+xml")
    #expect(OPDS.MediaType.opdsJSON == "application/opds+json")
    #expect(OPDS.MediaType.publicationJSON == "application/opds-publication+json")
  }
}
