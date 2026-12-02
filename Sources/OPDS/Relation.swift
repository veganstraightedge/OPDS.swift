//
// Relation.swift
// OPDS
//

extension OPDS {
  /// Link relations OPDS defines, and the translation between OPDS 1.2's acquisition relations and
  /// OPDS 2.0's short names.
  ///
  /// Links keep their relations as they were read. Writing Atom turns OPDS 2.0's short names into
  /// OPDS 1.2's URIs, and writing JSON turns them back, so each format gets its own vocabulary.
  public enum Relation {
    /// A generic acquisition: the publication itself.
    public static let acquisition = "http://opds-spec.org/acquisition"

    /// A publication that can be downloaded without payment.
    public static let openAccess = "http://opds-spec.org/acquisition/open-access"

    /// A publication that can be borrowed.
    public static let borrow = "http://opds-spec.org/acquisition/borrow"

    /// A publication that can be bought.
    public static let buy = "http://opds-spec.org/acquisition/buy"

    /// A sample or preview of a publication.
    public static let sample = "http://opds-spec.org/acquisition/sample"

    /// A subscription to a publication.
    public static let subscribe = "http://opds-spec.org/acquisition/subscribe"

    /// A publication's cover.
    public static let image = "http://opds-spec.org/image"

    /// A small version of a publication's cover.
    public static let thumbnail = "http://opds-spec.org/image/thumbnail"

    /// A facet: a link to a subset or a reordering of a feed's publications.
    public static let facet = "http://opds-spec.org/facet"

    /// A complete acquisition feed, meant for crawling.
    public static let crawlable = "http://opds-spec.org/crawlable"

    /// A person's own publications.
    public static let shelf = "http://opds-spec.org/shelf"

    /// A person's subscriptions.
    public static let subscriptions = "http://opds-spec.org/subscriptions"

    /// The newest publications.
    public static let sortNew = "http://opds-spec.org/sort/new"

    /// The most popular publications.
    public static let sortPopular = "http://opds-spec.org/sort/popular"

    /// Publications picked by the catalog.
    public static let featured = "http://opds-spec.org/featured"

    /// Publications picked for one person.
    public static let recommended = "http://opds-spec.org/recommended"

    /// An OPDS Page Streaming Extension link: a template for each page's image.
    public static let pageStream = "http://vaemendis.net/opds-pse/stream"

    /// OPDS 1.2's acquisition relations and their OPDS 2.0 short names (OPDS 2.0, section 5.3).
    private static let opds2Names: [(opds1: String, opds2: String)] = [
      (acquisition, "acquisition"),
      (borrow, "borrow"),
      (buy, "buy"),
      (openAccess, "download"),
      (sample, "preview"),
      (subscribe, "subscribe"),
    ]

    /// `relation` as OPDS 2.0 names it.
    ///
    /// "http://opds-spec.org/acquisition/open-access" is "download", for one. Other relations are
    /// returned as they are.
    public static func opds2(_ relation: String) -> String {
      opds2Names.first { $0.opds1 == relation }?.opds2 ?? relation
    }

    /// `relation` as OPDS 1.2 names it.
    ///
    /// "download" is "http://opds-spec.org/acquisition/open-access", for one. Other relations are
    /// returned as they are.
    public static func opds1(_ relation: String) -> String {
      opds2Names.first { $0.opds2 == relation }?.opds1 ?? relation
    }

    /// Whether `relation` is an acquisition relation in either version.
    public static func isAcquisition(_ relation: String) -> Bool {
      relation.hasPrefix(acquisition) || opds2Names.contains { $0.opds2 == relation }
    }
  }
}
