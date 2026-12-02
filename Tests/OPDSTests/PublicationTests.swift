import Testing

@testable import OPDS

@Suite("Publication") struct PublicationTests {
  private let cover = OPDS.Link(href: "/cover.jpg", rels: [OPDS.Relation.image])
  private let thumbnail = OPDS.Link(href: "/thumbnail.jpg", rels: [OPDS.Relation.thumbnail])
  private let download = OPDS.Link(href: "/book.epub", rels: [OPDS.Relation.acquisition])
  private let stream = OPDS.Link(href: "/pse?page={pageNumber}", rels: [OPDS.Relation.pageStream])
  private let related = OPDS.Link(href: "/related", rels: ["related"])

  @Test func findsItsAcquisitionLinks() {
    let publication = OPDS.Publication(title: "Book", links: [related, download, stream])
    #expect(publication.acquisitionLinks == [download])
    #expect(publication.pageStreamLink == stream)
  }

  @Test func findsItsCoverAndThumbnail() {
    let publication = OPDS.Publication(title: "Book", images: [thumbnail, cover])
    #expect(publication.coverLink == cover)
    #expect(publication.thumbnailLink == thumbnail)
  }

  @Test func usesItsFirstUnlabeledImageAsItsCover() {
    let small = OPDS.Link(href: "/small.jpg")
    let large = OPDS.Link(href: "/large.jpg")
    let publication = OPDS.Publication(title: "Book", images: [small, large])
    #expect(publication.coverLink == small)
    #expect(publication.thumbnailLink == small)
  }

  @Test func hasNoCoverWithoutImages() {
    #expect(OPDS.Publication(title: "Book").coverLink == nil)
  }
}
