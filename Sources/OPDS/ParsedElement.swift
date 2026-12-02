//
// ParsedElement.swift
// OPDS
//

/// An XML element, with its namespace and its attributes' namespaces resolved.
struct ParsedElement: Equatable {
  /// An attribute's namespace, "" for an unprefixed attribute, and local name.
  struct AttributeName: Hashable {
    let namespace: String
    let name: String
  }

  let namespace: String
  let name: String
  var attributes: [AttributeName: String]
  var children: [ParsedElement] = []

  /// The text of the element and all its descendants, in document order.
  var text = ""

  /// The text, without surrounding whitespace, or `nil` when it's blank.
  var trimmedText: String? {
    Self.nonBlank(text)
  }

  /// The child elements with this name and namespace.
  func children(_ name: String, namespace: String) -> [ParsedElement] {
    children.filter { $0.name == name && $0.namespace == namespace }
  }

  /// The first child element with this name and namespace.
  func child(_ name: String, namespace: String) -> ParsedElement? {
    children.first { $0.name == name && $0.namespace == namespace }
  }

  /// The attribute's value, without surrounding whitespace, or `nil` when it's missing or blank.
  func attribute(_ name: String, namespace: String = "") -> String? {
    Self.nonBlank(attributes[AttributeName(namespace: namespace, name: name)])
  }

  /// `text` without surrounding whitespace, or `nil` when it's missing or blank.
  static func nonBlank(_ text: String?) -> String? {
    guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else { return nil }
    return trimmed
  }
}
