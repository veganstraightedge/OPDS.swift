import Testing

@testable import OPDS

@Suite("Relation") struct RelationTests {
  @Test func namesTheAcquisitionRelations() {
    #expect(OPDS.Relation.acquisition == "http://opds-spec.org/acquisition")
    #expect(OPDS.Relation.openAccess == "http://opds-spec.org/acquisition/open-access")
    #expect(OPDS.Relation.sample == "http://opds-spec.org/acquisition/sample")
    #expect(OPDS.Relation.pageStream == "http://vaemendis.net/opds-pse/stream")
  }

  @Test func translatesOPDS1RelationsToOPDS2() {
    #expect(OPDS.Relation.opds2("http://opds-spec.org/acquisition") == "acquisition")
    #expect(OPDS.Relation.opds2("http://opds-spec.org/acquisition/open-access") == "download")
    #expect(OPDS.Relation.opds2("http://opds-spec.org/acquisition/sample") == "preview")
    #expect(OPDS.Relation.opds2("self") == "self")
  }

  @Test func translatesOPDS2RelationsToOPDS1() {
    #expect(OPDS.Relation.opds1("borrow") == "http://opds-spec.org/acquisition/borrow")
    #expect(OPDS.Relation.opds1("download") == "http://opds-spec.org/acquisition/open-access")
    #expect(OPDS.Relation.opds1("next") == "next")
  }

  @Test func knowsAcquisitionRelations() {
    #expect(OPDS.Relation.isAcquisition("http://opds-spec.org/acquisition/buy"))
    #expect(OPDS.Relation.isAcquisition("preview"))
    #expect(!OPDS.Relation.isAcquisition("http://opds-spec.org/image"))
    #expect(!OPDS.Relation.isAcquisition(OPDS.Relation.pageStream))
  }
}
