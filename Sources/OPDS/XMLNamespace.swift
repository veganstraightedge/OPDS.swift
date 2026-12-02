//
// XMLNamespace.swift
// OPDS
//

/// The XML namespaces OPDS 1.2 feeds use, whatever prefixes a document gives them.
enum XMLNamespace {
  static let atom = "http://www.w3.org/2005/Atom"
  static let opds = "http://opds-spec.org/2010/catalog"
  static let dcterms = "http://purl.org/dc/terms/"
  static let dcElements = "http://purl.org/dc/elements/1.1/"
  static let openSearch = "http://a9.com/-/spec/opensearch/1.1/"
  static let thread = "http://purl.org/syndication/thread/1.0"
  static let pse = "http://vaemendis.net/opds-pse/ns"
  static let opf = "http://www.idpf.org/2007/opf"
  static let schema = "http://schema.org/"
}
