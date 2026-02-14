//
//  CurrencyAmountLabel.swift
//  BudgetFlowLite
//
//  Shows amount in given currency; optionally shows converted value in primary currency below.
//

import SwiftUI

struct CurrencyAmountLabel: View {
    let amount: Double
    let currencyCode: String
    var showConverted: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(format(amount, currencyCode))
                .font(.body)
            if showConverted {
                let primary = ExchangeRateService.primaryCurrency
                let converted = ExchangeRateService.convertToPrimary(amount: amount, from: currencyCode)
                Text("≈ \(format(converted, primary))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func format(_ value: Double, _ code: String) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: value)) ?? "\(value) \(code)"
    }
}
