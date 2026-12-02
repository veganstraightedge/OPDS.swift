import Foundation
import Testing

@testable import OPDS

@Test func hasAVersion() {
  #expect(!OPDS.version.isEmpty)
}

@Test func readsFixtures() throws {
  #expect(try !Fixture.data("opds1/cops-navigation.xml").isEmpty)
}
