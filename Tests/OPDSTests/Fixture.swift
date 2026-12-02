import Foundation

/// Files in `Tests/OPDSTests/Fixtures`, such as `opds1/cops-navigation.xml`.
enum Fixture {
  static func url(_ path: String) -> URL {
    Bundle.module.resourceURL!.appending(path: "Fixtures/\(path)")
  }

  static func data(_ path: String) throws -> Data {
    try Data(contentsOf: url(path))
  }
}
