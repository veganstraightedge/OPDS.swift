@testable import OPDS

/// Models with every link's relations translated, as a writer translates them, to compare a model
/// with the one read back from what was written.
extension Array where Element == String {
  /// The relations in OPDS 2.0's form, each once.
  var inOPDS2Form: [String] {
    var translated: [String] = []
    for relation in map(OPDS.Relation.opds2) where !translated.contains(relation) {
      translated.append(relation)
    }
    return translated
  }
}

extension OPDS.Link {
  var inOPDS2Form: OPDS.Link {
    var link = self
    link.rels = rels.inOPDS2Form
    return link
  }
}

extension OPDS.Publication {
  var inOPDS2Form: OPDS.Publication {
    var publication = self
    publication.links = links.map(\.inOPDS2Form)
    publication.images = images.map(\.inOPDS2Form)
    return publication
  }
}

extension OPDS.Feed {
  var inOPDS2Form: OPDS.Feed {
    var feed = self
    feed.links = links.map(\.inOPDS2Form)
    feed.navigation = navigation.map(\.inOPDS2Form)
    feed.publications = publications.map(\.inOPDS2Form)
    for index in groups.indices {
      feed.groups[index].links = groups[index].links.map(\.inOPDS2Form)
      feed.groups[index].navigation = groups[index].navigation.map(\.inOPDS2Form)
      feed.groups[index].publications = groups[index].publications.map(\.inOPDS2Form)
    }
    for index in facetGroups.indices {
      feed.facetGroups[index].links = facetGroups[index].links.map(\.inOPDS2Form)
    }
    return feed
  }
}
