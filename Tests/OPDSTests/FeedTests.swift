import Testing

@testable import OPDS

@Suite("Feed") struct FeedTests {
  @Test func findsLinksByRelation() {
    let links = [
      OPDS.Link(href: "/self", rels: ["self"]),
      OPDS.Link(href: "/start", rels: ["start"]),
      OPDS.Link(href: "/search", rels: ["search"]),
      OPDS.Link(href: "/next", rels: ["next"]),
      OPDS.Link(href: "/previous", rels: ["prev"]),
      OPDS.Link(href: "/first", rels: ["first"]),
      OPDS.Link(href: "/last", rels: ["last"]),
      OPDS.Link(href: "/up", rels: ["up"]),
    ]
    let feed = OPDS.Feed(title: "Feed", links: links)
    #expect(feed.selfLink?.href == "/self")
    #expect(feed.startLink?.href == "/start")
    #expect(feed.searchLink?.href == "/search")
    #expect(feed.nextLink?.href == "/next")
    #expect(feed.previousLink?.href == "/previous")
    #expect(feed.firstLink?.href == "/first")
    #expect(feed.lastLink?.href == "/last")
    #expect(feed.upLink?.href == "/up")
  }

  @Test func isANavigationFeedWithoutPublications() {
    let feed = OPDS.Feed(title: "Feed", navigation: [OPDS.Link(href: "/authors", title: "Authors")])
    #expect(feed.kind == .navigation)
  }

  @Test func isAnAcquisitionFeedWithPublications() {
    let feed = OPDS.Feed(title: "Feed", publications: [OPDS.Publication(title: "Book")])
    #expect(feed.kind == .acquisition)
  }
}
