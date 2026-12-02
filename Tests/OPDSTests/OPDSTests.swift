import Testing

@testable import OPDS

@Test func hasAVersion() {
  #expect(!OPDS.version.isEmpty)
}
