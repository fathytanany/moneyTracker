//
//  Account.swift
//  BudgetFlowLite
//
//  SwiftData model: account for cash, bank, savings, or credit.
//  Balance is computed in BalanceCalculator (openingBalance + income - expense ± transfers).
//

import Foundation
import SwiftData

@Model
final class Account {
    var id: UUID
    var name: String
    var type: String // cash, bank, savings, credit
    var currencyCode: String
    var openingBalance: Double

    init(
        id: UUID = UUID(),
        name: String,
        type: String,
        currencyCode: String,
        openingBalance: Double
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.currencyCode = currencyCode
        self.openingBalance = openingBalance
    }

    static let types = ["cash", "bank", "savings", "credit"]
}
