//
// Subject.swift
// OPDS
//

extension OPDS {
  /// A subject or genre: `atom:category` (OPDS 1.2), `subject` (OPDS 2.0).
  public struct Subject: Equatable, Hashable, Sendable {
    /// The subject's name: the category's label, or its term when there is no label (OPDS 1.2).
    public var name: String

    /// The subject's code in `scheme`: the category's term (OPDS 1.2).
    public var code: String?

    /// The scheme `code` belongs to, such as a BISAC URI.
    public var scheme: String?

    public init(name: String, code: String? = nil, scheme: String? = nil) {
      self.name = name
      self.code = code
      self.scheme = scheme
    }
  }
}
