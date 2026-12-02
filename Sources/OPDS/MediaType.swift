//
// MediaType.swift
// OPDS
//

extension OPDS {
  /// The media types of OPDS documents, for a link's `type`.
  public enum MediaType {
    /// An OPDS 1.2 navigation feed.
    public static let navigationFeed = "application/atom+xml;profile=opds-catalog;kind=navigation"

    /// An OPDS 1.2 acquisition feed.
    public static let acquisitionFeed = "application/atom+xml;profile=opds-catalog;kind=acquisition"

    /// An OPDS 1.2 catalog entry document.
    public static let entry = "application/atom+xml;type=entry;profile=opds-catalog"

    /// An OpenSearch description document.
    public static let openSearchDescription = "application/opensearchdescription+xml"

    /// An OPDS 2.0 feed.
    public static let opdsJSON = "application/opds+json"

    /// An OPDS 2.0 publication document.
    public static let publicationJSON = "application/opds-publication+json"
  }
}
