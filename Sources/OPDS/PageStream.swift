//
// PageStream.swift
// OPDS
//

import Foundation

extension OPDS {
  /// What an OPDS Page Streaming Extension (PSE) 1.2 link says about a publication's pages.
  public struct PageStream: Equatable, Hashable, Sendable {
    /// How many pages there are (`pse:count`).
    public var count: Int

    /// The last page read (`pse:lastRead`), as the server gives it.
    ///
    /// PSE 1.2 says this numbering starts at 1, while the stream's own page numbers start at 0. The
    /// number is kept as given.
    public var lastRead: Int?

    /// When the last page was read (`pse:lastReadDate`).
    public var lastReadDate: Date?

    public init(count: Int, lastRead: Int? = nil, lastReadDate: Date? = nil) {
      self.count = count
      self.lastRead = lastRead
      self.lastReadDate = lastReadDate
    }
  }
}
