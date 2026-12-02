//
// OpenSearchURL.swift
// OPDS
//

extension OPDS {
  /// A search URL template, from an OpenSearch description's `Url`.
  public struct OpenSearchURL: Equatable, Hashable, Sendable {
    /// The media type of the search results, such as an OPDS acquisition feed's.
    public var type: String

    /// The OpenSearch 1.1 template, such as `search?q={searchTerms}&page={startPage?}`.
    public var template: String

    /// What the results are, such as "results" or "self".
    public var rel: String?

    public init(type: String, template: String, rel: String? = nil) {
      self.type = type
      self.template = template
      self.rel = rel
    }

    /// The template with `terms` and `parameters` filled in, percent-encoded.
    ///
    /// `{searchTerms}` is replaced with `terms`. Other parameters, such as `{count}` or
    /// `{atom:author?}`, are replaced with their value in `parameters`, keyed by their name as the
    /// template writes it. A missing optional parameter is left blank; a missing `startPage` or
    /// `startIndex` is "1", and any other missing parameter is left blank.
    public func searchHref(terms: String, parameters: [String: String] = [:]) -> String {
      var href = ""
      var rest = Substring(template)
      while let opening = rest.firstIndex(of: "{") {
        href += rest[..<opening]
        rest = rest[opening...]
        guard let closing = rest.firstIndex(of: "}") else { break }
        let token = rest[rest.index(after: opening)..<closing]
        href += value(token: String(token), terms: terms, parameters: parameters)
        rest = rest[rest.index(after: closing)...]
      }
      return href + rest
    }

    /// The text a template token, such as "count?", is replaced with.
    private func value(token: String, terms: String, parameters: [String: String]) -> String {
      let isOptional = token.hasSuffix("?")
      let name = isOptional ? String(token.dropLast()) : token
      if name == "searchTerms" {
        return Self.percentEncoded(terms)
      }
      if let value = parameters[name] {
        return Self.percentEncoded(value)
      }
      if !isOptional, name == "startPage" || name == "startIndex" {
        return "1"
      }
      return ""
    }

    /// `text` with everything but RFC 3986's unreserved characters percent-encoded as UTF-8.
    private static func percentEncoded(_ text: String) -> String {
      var encoded = ""
      for byte in text.utf8 {
        let character = Character(Unicode.Scalar(byte))
        if byte < 0x80, character.isLetter || character.isNumber || "-._~".contains(character) {
          encoded.append(character)
        } else {
          encoded += "%" + String(byte, radix: 16, uppercase: true).leftPadded(to: 2)
        }
      }
      return encoded
    }
  }
}

extension String {
  /// The string with zeros before it, to make it `length` characters long.
  fileprivate func leftPadded(to length: Int) -> String {
    String(repeating: "0", count: max(0, length - count)) + self
  }
}
