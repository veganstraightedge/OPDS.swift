//
// OpenSearchReader.swift
// OPDS
//

import Foundation

/// Reads OpenSearch 1.1 description documents.
struct OpenSearchReader {
  private let root: ParsedElement

  init(data: Data) throws {
    root = try ElementTree.parse(data)
  }

  func description() throws -> OPDS.OpenSearchDescription {
    guard root.namespace == XMLNamespace.openSearch, root.name == "OpenSearchDescription",
      let shortName = text(of: "ShortName")
    else { throw OPDS.ParseError.notOpenSearchDescription }

    return OPDS.OpenSearchDescription(
      shortName: shortName,
      description: text(of: "Description"),
      developer: text(of: "Developer"),
      language: text(of: "Language"),
      inputEncoding: text(of: "InputEncoding"),
      outputEncoding: text(of: "OutputEncoding"),
      urls: root.children("Url", namespace: XMLNamespace.openSearch).compactMap(url),
      images: root.children("Image", namespace: XMLNamespace.openSearch).compactMap(image)
    )
  }

  private func url(_ element: ParsedElement) -> OPDS.OpenSearchURL? {
    guard let type = element.attribute("type"), let template = element.attribute("template") else { return nil }
    return OPDS.OpenSearchURL(type: type, template: template, rel: element.attribute("rel"))
  }

  private func image(_ element: ParsedElement) -> OPDS.OpenSearchImage? {
    guard let url = element.trimmedText else { return nil }
    return OPDS.OpenSearchImage(
      url: url,
      type: element.attribute("type"),
      width: element.attribute("width").flatMap { Int($0) },
      height: element.attribute("height").flatMap { Int($0) }
    )
  }

  private func text(of name: String) -> String? {
    root.child(name, namespace: XMLNamespace.openSearch)?.trimmedText
  }
}
