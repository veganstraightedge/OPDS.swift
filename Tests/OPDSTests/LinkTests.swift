import Foundation
import Testing

@testable import OPDS

@Suite("Link") struct LinkTests {
  @Test func defaultsToNoRelations() {
    let link = OPDS.Link(href: "/feed")
    #expect(link.rels.isEmpty)
    #expect(link.rel == nil)
    #expect(!link.templated)
    #expect(!link.isActiveFacet)
  }

  @Test func hasItsFirstRelation() {
    let link = OPDS.Link(href: "/sample", rels: [OPDS.Relation.sample, "preview"])
    #expect(link.rel == OPDS.Relation.sample)
    #expect(link.has(rel: "preview"))
    #expect(!link.has(rel: "self"))
  }

  @Test func isAnAcquisitionWhenAnyRelationIs() {
    #expect(OPDS.Link(href: "/a", rels: ["alternate", OPDS.Relation.buy]).isAcquisition)
    #expect(OPDS.Link(href: "/a", rels: ["borrow"]).isAcquisition)
    #expect(!OPDS.Link(href: "/a", rels: [OPDS.Relation.image]).isAcquisition)
  }

  @Test func holdsPricesAndIndirectAcquisitions() {
    let epub = OPDS.IndirectAcquisition(type: "application/epub+zip")
    let link = OPDS.Link(
      href: "/buy",
      rels: [OPDS.Relation.buy],
      prices: [OPDS.Price(currency: "USD", value: Decimal(string: "1.99")!)],
      indirectAcquisitions: [OPDS.IndirectAcquisition(type: "application/zip", children: [epub])]
    )
    #expect(link.prices.first?.currency == "USD")
    #expect(link.indirectAcquisitions.first?.children == [epub])
  }
}
