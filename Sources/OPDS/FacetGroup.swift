//
// FacetGroup.swift
// OPDS
//

extension OPDS {
  /// A titled set of facet links, such as "Sort" or "Language".
  public struct FacetGroup: Equatable, Hashable, Sendable {
    /// The group's title, which is "" for OPDS 1.2 facets that name no group.
    public var title: String

    public var links: [Link]

    public init(title: String, links: [Link] = []) {
      self.title = title
      self.links = links
    }
  }
}
