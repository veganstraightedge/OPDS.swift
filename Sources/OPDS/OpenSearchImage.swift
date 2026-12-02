//
// OpenSearchImage.swift
// OPDS
//

extension OPDS {
  /// An icon for a search engine, from an OpenSearch description's `Image`.
  public struct OpenSearchImage: Equatable, Hashable, Sendable {
    public var url: String
    public var type: String?
    public var width: Int?
    public var height: Int?

    public init(url: String, type: String? = nil, width: Int? = nil, height: Int? = nil) {
      self.url = url
      self.type = type
      self.width = width
      self.height = height
    }
  }
}
