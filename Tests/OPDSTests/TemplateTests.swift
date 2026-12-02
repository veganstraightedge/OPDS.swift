import Testing

@testable import OPDS

@Suite("Templated links") struct TemplateTests {
  @Test func expandsAnRFC6570Template() {
    let search = OPDS.Link(href: "https://catalog.feedbooks.com/search.json{?query}", rels: ["search"], templated: true)
    #expect(search.expand(["query": "jules verne"]) == "https://catalog.feedbooks.com/search.json?query=jules%20verne")
  }

  @Test func expandsARelativeTemplate() {
    let search = OPDS.Link(href: "search{?query}", templated: true)
    #expect(search.expand(["query": "robot"]) == "search?query=robot")
  }

  @Test func dropsMissingVariables() {
    let search = OPDS.Link(href: "/search{?query,page}", templated: true)
    #expect(search.expand(["query": "robot"]) == "/search?query=robot")
  }
}
