//
// Timestamp.swift
// OPDS
//

import Foundation

/// Reads and writes the dates in feeds.
enum Timestamp {
  /// An ISO 8601 time, with or without fractional seconds, in UTC or with an offset, or a date,
  /// read as midnight UTC; `nil` when it's neither.
  static func date(from text: String) -> Date? {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    let styles = [
      Date.ISO8601FormatStyle(),
      Date.ISO8601FormatStyle(includingFractionalSeconds: true),
      Date.ISO8601FormatStyle().year().month().day(),
    ]
    for style in styles {
      if let date = try? Date(trimmed, strategy: style) {
        return date
      }
    }
    return nil
  }

  /// `date` in UTC, to the second, such as "2010-01-10T10:01:11Z".
  static func string(from date: Date) -> String {
    date.formatted(Date.ISO8601FormatStyle())
  }
}
