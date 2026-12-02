//
// Publication.swift
// OPDS
//

import Foundation

extension OPDS {
  /// A publication: an Atom entry with acquisition links (OPDS 1.2), or a publication (OPDS 2.0).
  public struct Publication: Equatable, Hashable, Sendable {
    /// `atom:id` (OPDS 1.2), `identifier` (OPDS 2.0).
    public var identifier: String?

    public var title: String
    public var subtitle: String?
    public var authors: [Contributor]

    /// Everyone else credited, each with their role.
    public var contributors: [Contributor]

    public var publisher: String?

    /// The publication's language, such as "en".
    public var language: String?

    /// When the publication was first published, as written, since dates such as "1917" are valid.
    public var published: String?

    /// When the entry last changed: `atom:updated` (OPDS 1.2), `modified` (OPDS 2.0).
    public var updated: Date?

    /// `atom:summary` (OPDS 1.2), `description` (OPDS 2.0).
    public var summary: String?

    /// The text of `atom:content` (OPDS 1.2), often a longer description.
    public var content: String?

    /// How many pages the publication has (OPDS 2.0).
    public var numberOfPages: Int?

    public var subjects: [Subject]
    public var series: [Series]

    /// All links but images, including acquisition and page streaming links.
    public var links: [Link]

    /// Covers and thumbnails.
    public var images: [Link]

    public init(
      identifier: String? = nil,
      title: String,
      subtitle: String? = nil,
      authors: [Contributor] = [],
      contributors: [Contributor] = [],
      publisher: String? = nil,
      language: String? = nil,
      published: String? = nil,
      updated: Date? = nil,
      summary: String? = nil,
      content: String? = nil,
      numberOfPages: Int? = nil,
      subjects: [Subject] = [],
      series: [Series] = [],
      links: [Link] = [],
      images: [Link] = []
    ) {
      self.identifier = identifier
      self.title = title
      self.subtitle = subtitle
      self.authors = authors
      self.contributors = contributors
      self.publisher = publisher
      self.language = language
      self.published = published
      self.updated = updated
      self.summary = summary
      self.content = content
      self.numberOfPages = numberOfPages
      self.subjects = subjects
      self.series = series
      self.links = links
      self.images = images
    }

    /// The links to get the publication.
    public var acquisitionLinks: [Link] {
      links.filter(\.isAcquisition)
    }

    /// The first OPDS Page Streaming Extension link, to read the publication page by page.
    public var pageStreamLink: Link? {
      links.first { $0.has(rel: Relation.pageStream) }
    }

    /// The cover: the image with the cover relation, or else the first image that isn't a thumbnail.
    public var coverLink: Link? {
      images.first { $0.has(rel: Relation.image) } ?? images.first { !$0.has(rel: Relation.thumbnail) }
    }

    /// The thumbnail: the image with the thumbnail relation, or else the cover.
    public var thumbnailLink: Link? {
      images.first { $0.has(rel: Relation.thumbnail) } ?? coverLink
    }
  }
}

extension OPDS.Publication {
  /// Reads an OPDS 1.2 catalog entry document.
  public init(atom data: Data) throws {
    self = try AtomReader(data: data).entry()
  }
}

extension OPDS.Publication {
  /// Reads an OPDS 2.0 publication document.
  public init(json data: Data) throws {
    self = try JSONReader(data: data).publication()
  }
}

extension OPDS.Publication {
  /// The publication as an OPDS 1.2 Atom entry document, in UTF-8.
  public func atom() -> Data {
    AtomWriter().entry(self)
  }
}

extension OPDS.Publication {
  /// The publication as an OPDS 2.0 publication document, pretty-printed with sorted keys.
  public func json() throws -> Data {
    try JSONWriter().publication(self)
  }
}
