//
// OpenSearchWriter.swift
// OPDS
//

import AEXML
import Foundation

/// Writes OpenSearch 1.1 description documents.
struct OpenSearchWriter {
  func xml(_ description: OPDS.OpenSearchDescription) -> Data {
    let document = AEXMLDocument()
    let root = document.addChild(name: "OpenSearchDescription", attributes: ["xmlns": XMLNamespace.openSearch])
    root.addChild(name: "ShortName", value: description.shortName)
    addText("Description", description.description, to: root)
    addText("Developer", description.developer, to: root)
    addText("Language", description.language, to: root)
    addText("InputEncoding", description.inputEncoding, to: root)
    addText("OutputEncoding", description.outputEncoding, to: root)
    for image in description.images {
      var attributes: [String: String] = [:]
      attributes["type"] = image.type
      attributes["width"] = image.width.map(String.init)
      attributes["height"] = image.height.map(String.init)
      root.addChild(name: "Image", value: image.url, attributes: attributes)
    }
    for url in description.urls {
      var attributes = ["type": url.type, "template": url.template]
      attributes["rel"] = url.rel
      root.addChild(name: "Url", attributes: attributes)
    }
    return Data(document.xml.utf8)
  }

  private func addText(_ name: String, _ text: String?, to parent: AEXMLElement) {
    guard let text else { return }
    parent.addChild(name: name, value: text)
  }
}
