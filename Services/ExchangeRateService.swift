//
//  ExchangeRateService.swift
//  BudgetFlowLite
//
//  In-app static exchange rate dictionary. Primary currency stored in UserDefaults.
//  Converts amounts to primary currency for display (e.g. "≈ X USD" below account balance).
//

import Foundation

enum ExchangeRateService {
    private static let primaryCurrencyKey = "primaryCurrency"

    /// Static rates relative to USD (USD = 1). Add more as needed.
    private static let ratesToUSD: [String: Double] = [
        "USD": 1.0,
        "EUR": 0.92,
        "GBP": 0.79,
        "JPY": 149.0,
        "CAD": 1.36,
        "AUD": 1.53,
        "CHF": 0.88
    ]

    static var supportedCurrencyCodes: [String] {
        Array(ratesToUSD.keys).sorted()
    }

    /// Primary currency for display (e.g. net worth, "converted to" under accounts).
    static var primaryCurrency: String {
        get {
            if let stored = UserDefaults.standard.string(forKey: primaryCurrencyKey),
               ratesToUSD[stored] != nil {
                return stored
            }
            return "USD"
        }
        set {
            if ratesToUSD[newValue] != nil {
                UserDefaults.standard.set(newValue, forKey: primaryCurrencyKey)
            }
        }
    }

    /// Convert amount from one currency to another using USD as base.
    /// Returns amount in 'to' currency.
    static func convert(amount: Double, from fromCode: String, to toCode: String) -> Double {
        guard let fromRate = ratesToUSD[fromCode], let toRate = ratesToUSD[toCode] else {
            return amount
        }
        let inUSD = amount / fromRate
        return inUSD * toRate
    }

    /// Convert amount to primary currency.
    static func convertToPrimary(amount: Double, from fromCode: String) -> Double {
        convert(amount: amount, from: fromCode, to: primaryCurrency)
    }
}
