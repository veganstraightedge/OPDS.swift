//
// ParseError.swift
// OPDS
//

extension OPDS {
  /// Why a document couldn't be read.
  public enum ParseError: Error, Equatable, Hashable, Sendable {
    /// The XML isn't an Atom feed or entry.
    case notAtom

    /// The data isn't a JSON object.
    case notJSON

    /// The XML isn't an OpenSearch description.
    case notOpenSearchDescription

    /// A feed, group, facet group, or publication has no title, which OPDS requires.
    case missingTitle

    /// The data is neither XML nor JSON.
    case unrecognizedFormat

    /// The XML is malformed, with the parser's explanation.
    case invalidXML(String)
  }
}
