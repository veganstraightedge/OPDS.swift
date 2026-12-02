//
// ElementTree.swift
// OPDS
//

import Foundation

/// Reads XML into `ParsedElement`s with Foundation's `XMLParser`, resolving namespaces.
///
/// `XMLParser` resolves element namespaces but reports attributes with their prefixes, so the
/// prefixes in scope are tracked to resolve those too.
final class ElementTree: NSObject, XMLParserDelegate {
  /// The root element of `data`.
  static func parse(_ data: Data) throws -> ParsedElement {
    let tree = ElementTree()
    let parser = XMLParser(data: data)
    parser.shouldProcessNamespaces = true
    parser.shouldReportNamespacePrefixes = true
    parser.shouldResolveExternalEntities = false
    parser.delegate = tree
    guard parser.parse(), let root = tree.root else {
      let reason = parser.parserError?.localizedDescription ?? "No root element"
      throw OPDS.ParseError.invalidXML(reason)
    }
    return root
  }

  private var open: [ParsedElement] = []
  private var root: ParsedElement?

  /// Each prefix's namespaces, innermost last.
  private var prefixes: [String: [String]] = [:]

  func parser(_ parser: XMLParser, didStartMappingPrefix prefix: String, toURI namespaceURI: String) {
    prefixes[prefix, default: []].append(namespaceURI)
  }

  func parser(_ parser: XMLParser, didEndMappingPrefix prefix: String) {
    prefixes[prefix]?.removeLast()
  }

  func parser(
    _ parser: XMLParser,
    didStartElement elementName: String,
    namespaceURI: String?,
    qualifiedName: String?,
    attributes attributeDict: [String: String] = [:]
  ) {
    var attributes: [ParsedElement.AttributeName: String] = [:]
    for (qualifiedName, value) in attributeDict {
      attributes[attributeName(qualifiedName)] = value
    }
    open.append(ParsedElement(namespace: namespaceURI ?? "", name: elementName, attributes: attributes))
  }

  func parser(_ parser: XMLParser, didEndElement elementName: String, namespaceURI: String?, qualifiedName: String?) {
    let element = open.removeLast()
    guard !open.isEmpty else {
      root = element
      return
    }
    open[open.count - 1].children.append(element)
    open[open.count - 1].text += element.text
  }

  func parser(_ parser: XMLParser, foundCharacters string: String) {
    guard !open.isEmpty else { return }
    open[open.count - 1].text += string
  }

  func parser(_ parser: XMLParser, foundCDATA block: Data) {
    guard !open.isEmpty else { return }
    open[open.count - 1].text += String(decoding: block, as: UTF8.self)
  }

  /// An attribute's namespace and local name, from its qualified name, such as "pse:count".
  ///
  /// Unprefixed attributes are in no namespace, so their namespace is "".
  private func attributeName(_ qualifiedName: String) -> ParsedElement.AttributeName {
    let parts = qualifiedName.split(separator: ":", maxSplits: 1).map(String.init)
    guard parts.count == 2 else { return ParsedElement.AttributeName(namespace: "", name: qualifiedName) }
    let namespace = prefixes[parts[0]]?.last ?? parts[0]
    return ParsedElement.AttributeName(namespace: namespace, name: parts[1])
  }
}
