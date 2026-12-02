import Foundation
import Testing

@testable import OPDS

@Suite("Timestamps") struct TimestampTests {
  @Test func readsUTCTimes() {
    #expect(Timestamp.date(from: "2010-01-10T10:01:11Z") == Date(timeIntervalSince1970: 1_263_117_671))
  }

  @Test func readsOffsetsAndFractionalSeconds() {
    #expect(Timestamp.date(from: "2026-12-02T13:25:14+01:00") == Timestamp.date(from: "2026-12-02T12:25:14Z"))
    #expect(Timestamp.date(from: "2010-01-10T10:01:11.500Z") == Date(timeIntervalSince1970: 1_263_117_671.5))
  }

  @Test func readsDatesAsMidnightUTC() {
    #expect(Timestamp.date(from: "2025-06-30") == Timestamp.date(from: "2025-06-30T00:00:00Z"))
  }

  @Test func ignoresWhatItCantRead() {
    #expect(Timestamp.date(from: "yesterday") == nil)
  }

  @Test func writesUTCTimes() {
    #expect(Timestamp.string(from: Date(timeIntervalSince1970: 1_263_117_671)) == "2010-01-10T10:01:11Z")
  }
}
