//
// OpenSearchDescription.swift
// OPDS
//

import Foundation

extension OPDS {
  /// An OpenSearch 1.1 description document, which OPDS 1.2 feeds link to with the "search" relation.
  public struct OpenSearchDescription: Equatable, Hashable, Sendable {
    public var shortName: String
    public var description: String?
    public var developer: String?

    /// The language of the search results, such as "en-US".
    public var language: String?

    public var inputEncoding: String?
    public var outputEncoding: String?
    public var urls: [OpenSearchURL]
    public var images: [OpenSearchImage]

    public init(
      shortName: String,
      description: String? = nil,
      developer: String? = nil,
      language: String? = nil,
      inputEncoding: String? = nil,
      outputEncoding: String? = nil,
      urls: [OpenSearchURL] = [],
      images: [OpenSearchImage] = []
    ) {
      self.shortName = shortName
      self.description = description
      self.developer = developer
      self.language = language
      self.inputEncoding = inputEncoding
      self.outputEncoding = outputEncoding
      self.urls = urls
      self.images = images
    }

    /// Reads an OpenSearch description document.
    public init(xml data: Data) throws {
      self = try OpenSearchReader(data: data).description()
    }

    /// The description as an OpenSearch 1.1 description document, in UTF-8.
    public func xml() -> Data {
      OpenSearchWriter().xml(self)
    }

    /// The first URL whose results have exactly this media type.
    public func url(type: String) -> OpenSearchURL? {
      urls.first { $0.type == type }
    }

    /// The URL whose results are an OPDS catalog feed, or else any Atom feed.
    public var atomURL: OpenSearchURL? {
      let atomURLs = urls.filter { $0.type.hasPrefix("application/atom+xml") }
      return atomURLs.first { $0.type.contains("profile=opds-catalog") } ?? atomURLs.first
    }
  }
}
