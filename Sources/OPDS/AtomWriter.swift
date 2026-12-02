//
// AtomWriter.swift
// OPDS
//

import AEXML
import Foundation

/// Writes OPDS 1.2 Atom feeds and entries.
struct AtomWriter {
  /// The namespaces declared on every root element, so any element may be written.
  private static let namespaces = [
    "xmlns": XMLNamespace.atom,
    "xmlns:opds": XMLNamespace.opds,
    "xmlns:dcterms": XMLNamespace.dcterms,
    "xmlns:opensearch": XMLNamespace.openSearch,
    "xmlns:thr": XMLNamespace.thread,
    "xmlns:pse": XMLNamespace.pse,
    "xmlns:opf": XMLNamespace.opf,
    "xmlns:schema": XMLNamespace.schema,
  ]

  func feed(_ feed: OPDS.Feed) -> Data {
    let document = AEXMLDocument()
    let root = document.addChild(name: "feed", attributes: Self.namespaces)
    root.addChild(name: "id", value: feed.identifier ?? feed.selfLink?.href ?? feed.title)
    root.addChild(name: "title", value: feed.title)
    addText("subtitle", feed.subtitle, to: root)
    addDate("updated", feed.updated, to: root)
    addText("icon", feed.icon, to: root)
    addContributors("author", feed.authors, to: root)
    for link in feed.links {
      addLink(link, to: root)
    }
    for group in feed.facetGroups {
      for facet in group.links {
        addFacet(facet, group: group.title, to: root)
      }
    }
    addText("opensearch:totalResults", feed.numberOfItems.map(String.init), to: root)
    addText("opensearch:itemsPerPage", feed.itemsPerPage.map(String.init), to: root)
    addText("opensearch:startIndex", feed.startIndex.map(String.init), to: root)

    for navigation in feed.navigation {
      addNavigationEntry(navigation, updated: feed.updated, collection: nil, to: root)
    }
    for publication in feed.publications {
      addEntry(publication, collection: nil, to: root)
    }
    for group in feed.groups {
      let collection = collectionLink(group)
      for navigation in group.navigation {
        addNavigationEntry(navigation, updated: feed.updated, collection: collection, to: root)
      }
      for publication in group.publications {
        addEntry(publication, collection: collection, to: root)
      }
    }
    return Data(document.xml.utf8)
  }

  func entry(_ publication: OPDS.Publication) -> Data {
    let document = AEXMLDocument()
    let root = document.addChild(name: "entry", attributes: Self.namespaces)
    fill(root, with: publication, collection: nil)
    return Data(document.xml.utf8)
  }

  /// A link to a group's own feed, for each of its entries (OPDS 1.2, section 5.2.3), when the
  /// group has a self link.
  private func collectionLink(_ group: OPDS.Group) -> OPDS.Link? {
    guard let groupLink = group.links.first(where: { $0.has(rel: "self") }) else { return nil }
    return OPDS.Link(href: groupLink.href, rels: ["collection"], title: group.title)
  }

  /// A navigation link as an entry with the link's title, an ID of its href, and a "subsection"
  /// relation when it has none.
  private func addNavigationEntry(
    _ navigation: OPDS.Link, updated: Date?, collection: OPDS.Link?, to root: AEXMLElement
  ) {
    let entry = root.addChild(name: "entry")
    entry.addChild(name: "title", value: navigation.title ?? navigation.href)
    entry.addChild(name: "id", value: navigation.href)
    addDate("updated", updated, to: entry)
    var link = navigation
    link.title = nil
    if link.rels.isEmpty {
      link.rels = ["subsection"]
    }
    addLink(link, to: entry)
    if let collection {
      addLink(collection, to: entry)
    }
  }

  private func addEntry(_ publication: OPDS.Publication, collection: OPDS.Link?, to root: AEXMLElement) {
    fill(root.addChild(name: "entry"), with: publication, collection: collection)
  }

  private func fill(_ entry: AEXMLElement, with publication: OPDS.Publication, collection: OPDS.Link?) {
    let selfLink = publication.links.first { $0.has(rel: "self") }
    entry.addChild(name: "id", value: publication.identifier ?? selfLink?.href ?? publication.title)
    entry.addChild(name: "title", value: publication.title)
    addText("subtitle", publication.subtitle, to: entry)
    addDate("updated", publication.updated, to: entry)
    addContributors("author", publication.authors, to: entry)
    addContributors("contributor", publication.contributors, to: entry)
    addText("dcterms:publisher", publication.publisher, to: entry)
    addText("dcterms:language", publication.language, to: entry)
    addText("dcterms:issued", publication.published, to: entry)
    if let summary = publication.summary {
      entry.addChild(name: "summary", value: summary, attributes: ["type": "text"])
    }
    if let content = publication.content {
      entry.addChild(name: "content", value: content, attributes: ["type": "text"])
    }
    for subject in publication.subjects {
      var attributes = ["term": subject.code ?? subject.name, "label": subject.name]
      attributes["scheme"] = subject.scheme
      entry.addChild(name: "category", attributes: attributes)
    }
    for series in publication.series {
      var attributes = ["schema:name": series.name]
      attributes["schema:position"] = series.position.map(Self.number)
      attributes["schema:url"] = series.uri
      entry.addChild(name: "schema:Series", attributes: attributes)
    }
    for link in publication.links {
      addLink(link, to: entry)
    }
    for image in publication.images {
      addLink(Self.cover(image), to: entry)
    }
    if let collection {
      addLink(collection, to: entry)
    }
  }

  /// An image with the cover relation when it has neither the cover nor the thumbnail relation,
  /// as OPDS 2.0's images don't, since OPDS 1.2 tells images from other links by their relation.
  private static func cover(_ image: OPDS.Link) -> OPDS.Link {
    guard !image.has(rel: OPDS.Relation.image), !image.has(rel: OPDS.Relation.thumbnail) else { return image }
    var cover = image
    cover.rels = [OPDS.Relation.image]
    return cover
  }

  /// A facet link, in the facet group `group` unless that's "".
  private func addFacet(_ facet: OPDS.Link, group: String, to root: AEXMLElement) {
    var link = facet
    link.rels = [OPDS.Relation.facet]
    link.facetGroup = group.isEmpty ? nil : group
    addLink(link, to: root)
  }

  /// An `atom:link` with the first of the link's relations, in OPDS 1.2's form, since Atom links
  /// have one.
  private func addLink(_ link: OPDS.Link, to parent: AEXMLElement) {
    var attributes = ["href": link.href]
    attributes["rel"] = link.rel.map(OPDS.Relation.opds1)
    attributes["type"] = link.type
    attributes["title"] = link.title
    attributes["thr:count"] = link.count.map(String.init)
    attributes["opds:facetGroup"] = link.facetGroup
    attributes["opds:activeFacet"] = link.isActiveFacet ? "true" : nil
    if let pageStream = link.pageStream {
      attributes["pse:count"] = String(pageStream.count)
      attributes["pse:lastRead"] = pageStream.lastRead.map(String.init)
      attributes["pse:lastReadDate"] = pageStream.lastReadDate.map(Timestamp.string(from:))
    }
    let element = parent.addChild(name: "link", attributes: attributes)
    for price in link.prices {
      element.addChild(name: "opds:price", value: price.value.description, attributes: ["currencycode": price.currency])
    }
    for indirectAcquisition in link.indirectAcquisitions {
      addIndirectAcquisition(indirectAcquisition, to: element)
    }
  }

  private func addIndirectAcquisition(_ indirectAcquisition: OPDS.IndirectAcquisition, to parent: AEXMLElement) {
    let element = parent.addChild(name: "opds:indirectAcquisition", attributes: ["type": indirectAcquisition.type])
    for child in indirectAcquisition.children {
      addIndirectAcquisition(child, to: element)
    }
  }

  private func addContributors(_ name: String, _ contributors: [OPDS.Contributor], to parent: AEXMLElement) {
    for contributor in contributors {
      var attributes: [String: String] = [:]
      attributes["opf:role"] = contributor.role
      let element = parent.addChild(name: name, attributes: attributes)
      element.addChild(name: "name", value: contributor.name)
      addText("uri", contributor.uri, to: element)
    }
  }

  private func addText(_ name: String, _ text: String?, to parent: AEXMLElement) {
    guard let text else { return }
    parent.addChild(name: name, value: text)
  }

  /// A date element, left out when there's no date: the current time would make output differ
  /// from run to run.
  private func addDate(_ name: String, _ date: Date?, to parent: AEXMLElement) {
    addText(name, date.map(Timestamp.string(from:)), to: parent)
  }

  /// A number, without a fraction when it's whole, such as "3" or "0.5".
  private static func number(_ value: Double) -> String {
    value.rounded() == value && abs(value) < 1e15 ? String(Int(value)) : String(value)
  }
}
