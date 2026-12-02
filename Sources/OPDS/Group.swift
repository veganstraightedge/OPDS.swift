//
// Group.swift
// OPDS
//

extension OPDS {
  /// A titled part of an OPDS 2.0 feed, holding navigation links or publications.
  public struct Group: Equatable, Hashable, Sendable {
    public var title: String

    /// How many items there are in all, which may be more than the group shows.
    public var numberOfItems: Int?

    public var links: [Link]
    public var navigation: [Link]
    public var publications: [Publication]

    public init(
      title: String,
      numberOfItems: Int? = nil,
      links: [Link] = [],
      navigation: [Link] = [],
      publications: [Publication] = []
    ) {
      self.title = title
      self.numberOfItems = numberOfItems
      self.links = links
      self.navigation = navigation
      self.publications = publications
    }
  }
}
