//
// IndirectAcquisition.swift
// OPDS
//

extension OPDS {
  /// The media type an acquisition link ends up giving, when its own type is a step on the way,
  /// such as an HTML store page that sells an EPUB.
  public struct IndirectAcquisition: Equatable, Hashable, Sendable {
    /// The media type, such as "application/epub+zip".
    public var type: String

    /// What this type in turn holds, such as the formats inside a ZIP file.
    public var children: [IndirectAcquisition]

    public init(type: String, children: [IndirectAcquisition] = []) {
      self.type = type
      self.children = children
    }
  }
}
