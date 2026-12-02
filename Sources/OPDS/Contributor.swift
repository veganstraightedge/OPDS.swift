//
// Contributor.swift
// OPDS
//

extension OPDS {
  /// A person or organization credited on a feed or publication.
  public struct Contributor: Equatable, Hashable, Sendable {
    public var name: String

    /// How to sort by the name, such as "Verne, Jules" (OPDS 2.0).
    public var sortAs: String?

    /// An identifier, such as an ISNI URI (OPDS 2.0).
    public var identifier: String?

    /// A page about the contributor: `atom:uri` (OPDS 1.2), the first link's href (OPDS 2.0).
    public var uri: String?

    /// What they did, as read: `opf:role` (OPDS 1.2), such as "nrt", or the OPDS 2.0 key they were
    /// listed under, such as "translator".
    public var role: String?

    public init(name: String, sortAs: String? = nil, identifier: String? = nil, uri: String? = nil, role: String? = nil) {
      self.name = name
      self.sortAs = sortAs
      self.identifier = identifier
      self.uri = uri
      self.role = role
    }
  }
}
