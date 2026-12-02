//
// JSONValue.swift
// OPDS
//

import Foundation

/// Any JSON value, since OPDS 2.0 allows a string, an object, or an array of either in many places.
enum JSONValue: Codable, Equatable {
  case null
  case bool(Bool)
  case number(Decimal)
  case string(String)
  case array([JSONValue])
  case object([String: JSONValue])

  init(from decoder: any Decoder) throws {
    let container = try decoder.singleValueContainer()
    if container.decodeNil() {
      self = .null
    } else if let bool = try? container.decode(Bool.self) {
      self = .bool(bool)
    } else if let string = try? container.decode(String.self) {
      self = .string(string)
    } else if let number = try? container.decode(Decimal.self) {
      self = .number(number)
    } else if let array = try? container.decode([JSONValue].self) {
      self = .array(array)
    } else {
      self = .object(try container.decode([String: JSONValue].self))
    }
  }

  func encode(to encoder: any Encoder) throws {
    var container = encoder.singleValueContainer()
    switch self {
    case .null: try container.encodeNil()
    case .bool(let bool): try container.encode(bool)
    case .number(let number): try container.encode(number)
    case .string(let string): try container.encode(string)
    case .array(let array): try container.encode(array)
    case .object(let object): try container.encode(object)
    }
  }

  /// The value of an object's key, or `nil` for a missing key or a value that isn't an object.
  subscript(key: String) -> JSONValue? {
    guard case .object(let object) = self else { return nil }
    return object[key]
  }

  /// A string, without surrounding whitespace, or a number as text; `nil` when blank or otherwise.
  var string: String? {
    switch self {
    case .string(let string): ParsedElement.nonBlank(string)
    case .number(let number): number.description
    default: nil
    }
  }

  /// A whole number, written as a number or as text.
  var int: Int? {
    string.flatMap { Int($0) }
  }

  /// A number, written as a number or as text.
  var double: Double? {
    string.flatMap { Double($0) }
  }

  /// A number, written as a number or as text.
  var decimal: Decimal? {
    string.flatMap { Decimal(string: $0, locale: Locale(identifier: "en_US_POSIX")) }
  }

  var bool: Bool {
    self == .bool(true)
  }

  /// An array's elements, a single value as a one-element array, and `null` as none.
  var list: [JSONValue] {
    switch self {
    case .array(let array): array
    case .null: []
    default: [self]
    }
  }
}
