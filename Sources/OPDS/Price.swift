//
// Price.swift
// OPDS
//

import Foundation

extension OPDS {
  /// What an acquisition costs: OPDS 1.2's `opds:price`, OPDS 2.0's `price` property.
  public struct Price: Equatable, Hashable, Sendable {
    /// An ISO 4217 currency code, such as "USD".
    public var currency: String

    /// The amount, in `currency`.
    public var value: Decimal

    public init(currency: String, value: Decimal) {
      self.currency = currency
      self.value = value
    }
  }
}
