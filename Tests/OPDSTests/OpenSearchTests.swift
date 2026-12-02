import Foundation
import Testing

@testable import OPDS

@Suite("OpenSearch descriptions") struct OpenSearchTests {
  @Test func readsTheDescription() throws {
    let description = try OPDS.OpenSearchDescription(xml: Fixture.data("opensearch/standard-ebooks.xml"))
    #expect(description.shortName == "Standard Ebooks")
    #expect(description.description == "Search the Standard Ebooks catalog.")
    #expect(description.developer == "Standard Ebooks")
    #expect(description.language == "en-US")
    #expect(description.inputEncoding == "UTF-8")
    #expect(description.outputEncoding == "UTF-8")
    #expect(description.urls.count == 6)
    #expect(
      description.urls.first
        == OPDS.OpenSearchURL(
          type: OPDS.MediaType.openSearchDescription, template: "https://standardebooks.org/opensearch", rel: "self"))
    #expect(description.images.count == 3)
    #expect(
      description.images[1]
        == OPDS.OpenSearchImage(
          url: "https://standardebooks.org/images/favicons/favicon-32x32.png", type: "image/png", width: 32, height: 32))
  }

  @Test func findsAURLByType() throws {
    let description = try OPDS.OpenSearchDescription(xml: Fixture.data("opensearch/feedbooks.xml"))
    #expect(description.url(type: "text/html")?.template == "https://catalog.feedbooks.com/search.html?query={searchTerms}")
    #expect(description.url(type: "application/pdf") == nil)
  }

  @Test func prefersAnOPDSAtomURL() throws {
    let feedbooks = try OPDS.OpenSearchDescription(xml: Fixture.data("opensearch/feedbooks.xml"))
    #expect(feedbooks.atomURL?.type == OPDS.MediaType.acquisitionFeed)
    let cops = try OPDS.OpenSearchDescription(xml: Fixture.data("opensearch/cops.xml"))
    #expect(cops.atomURL?.template == "feed.php?query={searchTerms}")
  }

  @Test func fillsInTheSearchTerms() throws {
    let cops = try OPDS.OpenSearchDescription(xml: Fixture.data("opensearch/cops.xml"))
    #expect(cops.atomURL?.searchHref(terms: "jules verne & co") == "feed.php?query=jules%20verne%20%26%20co")
    #expect(cops.atomURL?.searchHref(terms: "Éire~ok") == "feed.php?query=%C3%89ire~ok")
  }

  @Test func fillsInDefaultsForOtherParameters() throws {
    let standardEbooks = try OPDS.OpenSearchDescription(xml: Fixture.data("opensearch/standard-ebooks.xml"))
    let url = try #require(standardEbooks.atomURL)
    #expect(url.searchHref(terms: "austen") == "https://standardebooks.org/feeds/opds/all?query=austen&per-page=&page=1")
    #expect(
      url.searchHref(terms: "austen", parameters: ["count": "12", "startPage": "2"])
        == "https://standardebooks.org/feeds/opds/all?query=austen&per-page=12&page=2")
  }

  @Test func fillsInOptionalAndQualifiedParameters() {
    let url = OPDS.OpenSearchURL(
      type: "application/atom+xml", template: "/s?q={searchTerms}&a={atom:author?}&l={language?}&x={custom}&broken={oops")
    #expect(url.searchHref(terms: "a", parameters: ["atom:author": "Verne"]) == "/s?q=a&a=Verne&l=&x=&broken={oops")
  }

  @Test func refusesOtherXML() throws {
    #expect(throws: OPDS.ParseError.notOpenSearchDescription) {
      try OPDS.OpenSearchDescription(xml: Fixture.data("opds1/pse-spec-feed.xml"))
    }
  }
}

@Suite("Writing OpenSearch descriptions") struct OpenSearchWritingTests {
  @Test(arguments: ["opensearch/standard-ebooks.xml", "opensearch/feedbooks.xml", "opensearch/cops.xml"])
  func roundTripsADescription(fixture: String) throws {
    let description = try OPDS.OpenSearchDescription(xml: Fixture.data(fixture))
    #expect(try OPDS.OpenSearchDescription(xml: description.xml()) == description)
  }

  @Test func writesTheOpenSearchNamespace() {
    let xml = String(decoding: OPDS.OpenSearchDescription(shortName: "Search").xml(), as: UTF8.self)
    #expect(xml.contains(#"<OpenSearchDescription xmlns="http://a9.com/-/spec/opensearch/1.1/">"#))
    #expect(xml.contains("<ShortName>Search</ShortName>"))
  }
}
