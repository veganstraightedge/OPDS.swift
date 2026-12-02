//
// Link.swift
// OPDS
//

import Foundation

extension OPDS {
  /// A link in a feed or publication: OPDS 1.2's `atom:link`, OPDS 2.0's Link Object.
  public struct Link: Equatable, Hashable, Sendable {
    /// Where the link points, as given: relative hrefs aren't resolved.
    public var href: String

    /// The link's relations, as read.
    ///
    /// An Atom link with no `rel` is "alternate" (RFC 4287), but is kept here with none.
    public var rels: [String]

    /// The media type of what the link points to.
    public var type: String?

    public var title: String?

    /// Whether `href` is an RFC 6570 URI template (OPDS 2.0), to fill in with `expand(_:)`.
    public var templated: Bool

    /// An image's height, in pixels (OPDS 2.0).
    public var height: Int?

    /// An image's width, in pixels (OPDS 2.0).
    public var width: Int?

    /// How many items are behind the link: `thr:count` (OPDS 1.2), `numberOfItems` (OPDS 2.0).
    public var count: Int?

    /// The facet group a facet link belongs to (OPDS 1.2's `opds:facetGroup`).
    public var facetGroup: String?

    /// Whether this facet is the one the feed shows: OPDS 1.2's `opds:activeFacet`, or a facet link
    /// with a "self" relation in OPDS 2.0.
    public var isActiveFacet: Bool

    /// What an acquisition costs.
    public var prices: [Price]

    /// The media types an acquisition ends up giving.
    public var indirectAcquisitions: [IndirectAcquisition]

    /// The page count and reading position of an OPDS Page Streaming Extension link.
    public var pageStream: PageStream?

    public init(
      href: String,
      rels: [String] = [],
      type: String? = nil,
      title: String? = nil,
      templated: Bool = false,
      height: Int? = nil,
      width: Int? = nil,
      count: Int? = nil,
      facetGroup: String? = nil,
      isActiveFacet: Bool = false,
      prices: [Price] = [],
      indirectAcquisitions: [IndirectAcquisition] = [],
      pageStream: PageStream? = nil
    ) {
      self.href = href
      self.rels = rels
      self.type = type
      self.title = title
      self.templated = templated
      self.height = height
      self.width = width
      self.count = count
      self.facetGroup = facetGroup
      self.isActiveFacet = isActiveFacet
      self.prices = prices
      self.indirectAcquisitions = indirectAcquisitions
      self.pageStream = pageStream
    }

    /// The first relation, or `nil` when there is none.
    public var rel: String? { rels.first }

    /// Whether `rel` is one of the link's relations.
    public func has(rel: String) -> Bool {
      rels.contains(rel)
    }

    /// Whether any relation is an acquisition relation, in OPDS 1.2's or OPDS 2.0's form.
    public var isAcquisition: Bool {
      rels.contains(where: Relation.isAcquisition)
    }

    /// `href` with an RFC 6570 template's variables filled in, such as `query` in
    /// `search{?query}`.
    ///
    /// Missing variables are left out. `href` is returned as it is when it isn't a template.
    public func expand(_ variables: [String: String]) -> String {
      guard let template = URL.Template(href) else { return href }
      var values: [URL.Template.VariableName: URL.Template.Value] = [:]
      for (name, value) in variables {
        values[URL.Template.VariableName(name)] = .text(value)
      }
      return URL(template: template, variables: values)?.absoluteString ?? href
    }

    /// The href of one page of an OPDS Page Streaming Extension link.
    ///
    /// `{pageNumber}` is replaced with `pageNumber`, numbered from 0. `{maxWidth}` is replaced with
    /// `maxWidth`, or with nothing when there is none, since PSE 1.2 says a client must replace it.
    /// Braces that are percent-encoded, such as `%7BpageNumber%7D`, are replaced too. Relative hrefs
    /// are resolved by the caller.
    public func pageHref(pageNumber: Int, maxWidth: Int? = nil) -> String {
      let width = maxWidth.map(String.init) ?? ""
      return Self.replacing(
        variable: "maxWidth", with: width, in: Self.replacing(variable: "pageNumber", with: String(pageNumber), in: href))
    }

    /// The URL of one page of an OPDS Page Streaming Extension link, from `pageHref(pageNumber:maxWidth:)`.
    public func pageURL(pageNumber: Int, maxWidth: Int? = nil) -> URL? {
      URL(string: pageHref(pageNumber: pageNumber, maxWidth: maxWidth))
    }

    /// `text` with `{variable}` replaced, in plain or percent-encoded braces of either case.
    private static func replacing(variable: String, with value: String, in text: String) -> String {
      var replaced = text.replacingOccurrences(of: "{\(variable)}", with: value)
      for opening in ["%7B", "%7b"] {
        for closing in ["%7D", "%7d"] {
          replaced = replaced.replacingOccurrences(of: "\(opening)\(variable)\(closing)", with: value)
        }
      }
      return replaced
    }
  }
}
