//
//  Investment.swift
//  BudgetFlowLite
//
//  SwiftData model: asset (stock, crypto, fund). Computed value and P/L are NOT persisted.
//  Investment P/L does NOT affect account balances, income/expense totals, or budget calculations.
//

import Foundation
import SwiftData

@Model
final class Investment {
    var id: UUID
    var assetName: String
    var ticker: String
    var assetType: String // stock, crypto, fund
    var units: Double
    var costBasis: Double
    var currentPrice: Double
    var lastUpdated: Date

    init(
        id: UUID = UUID(),
        assetName: String,
        ticker: String,
        assetType: String,
        units: Double,
        costBasis: Double,
        currentPrice: Double,
        lastUpdated: Date = Date()
    ) {
        self.id = id
        self.assetName = assetName
        self.ticker = ticker
        self.assetType = assetType
        self.units = units
        self.costBasis = costBasis
        self.currentPrice = currentPrice
        self.lastUpdated = lastUpdated
    }

    /// Current value = units * currentPrice. Not persisted.
    var investmentCurrentValue: Double {
        units * currentPrice
    }

    /// Profit/loss = (units * currentPrice) - costBasis. Not persisted.
    var investmentProfitLoss: Double {
        investmentCurrentValue - costBasis
    }

    static let assetTypes = ["stock", "crypto", "fund"]
}
