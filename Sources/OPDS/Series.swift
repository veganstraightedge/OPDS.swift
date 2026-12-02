//
// Series.swift
// OPDS
//

extension OPDS {
  /// A series a publication belongs to: `belongsTo.series` (OPDS 2.0), `schema:Series` (OPDS 1.2).
  public struct Series: Equatable, Hashable, Sendable {
    public var name: String

    /// Where the publication falls in the series, such as 3, or 0.5 for a prequel.
    public var position: Double?

    /// A page about the series.
    public var uri: String?

    public init(name: String, position: Double? = nil, uri: String? = nil) {
      self.name = name
      self.position = position
      self.uri = uri
    }
  }
}
