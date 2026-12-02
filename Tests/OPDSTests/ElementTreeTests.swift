import Foundation
import Testing

@testable import OPDS

@Suite("Element tree") struct ElementTreeTests {
  @Test func readsElementsByNamespace() throws {
    let root = try ElementTree.parse(Fixture.data("opds1/pse-spec-feed.xml"))
    #expect(root.name == "feed")
    #expect(root.namespace == XMLNamespace.atom)
    #expect(root.child("title", namespace: XMLNamespace.atom)?.trimmedText == "OPDS-PSE 1.2 example")
    #expect(root.children("entry", namespace: XMLNamespace.atom).count == 1)
  }

  @Test func readsAttributesByNamespaceWhateverTheirPrefix() throws {
    let root = try ElementTree.parse(Fixture.data("opds1/pse-spec-feed.xml"))
    let entry = try #require(root.child("entry", namespace: XMLNamespace.atom))
    let stream = try #require(entry.children("link", namespace: XMLNamespace.atom).last)
    #expect(stream.attribute("count", namespace: XMLNamespace.pse) == "35")
    #expect(stream.attribute("type") == "image/jpeg")
    #expect(stream.attribute("count") == nil)
  }

  @Test func readsTheTextOfMixedContent() throws {
    let xml = #"<content xmlns="http://www.w3.org/2005/Atom"> <p>One <b>two</b></p> three </content>"#
    let root = try ElementTree.parse(Data(xml.utf8))
    #expect(root.trimmedText == "One two three")
  }

  @Test func treatsBlankTextAsMissing() throws {
    let root = try ElementTree.parse(Data(#"<name xmlns="http://www.w3.org/2005/Atom">  </name>"#.utf8))
    #expect(root.trimmedText == nil)
  }

  @Test func throwsOnMalformedXML() {
    #expect(throws: OPDS.ParseError.self) {
      try ElementTree.parse(Data("<feed><title></feed>".utf8))
    }
  }
}
