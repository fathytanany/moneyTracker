//
//  PreviewData.swift
//  BudgetFlowLite
//
//  Sample data for SwiftUI previews. Use in-memory ModelContainer for #Preview.
//

import Foundation
import SwiftData
import SwiftUI

enum PreviewData {

    static var inMemoryContainer: ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: Account.self, Category.self, Transaction.self, RecurringRule.self, Budget.self, Investment.self, configurations: config)
        return container
    }

    static func seed(context: ModelContext) {
        let accounts = [
            Account(name: "Main Bank", type: "bank", currencyCode: "USD", openingBalance: 5000),
            Account(name: "Cash", type: "cash", currencyCode: "USD", openingBalance: 200),
            Account(name: "Savings", type: "savings", currencyCode: "USD", openingBalance: 10000)
        ]
        for a in accounts { context.insert(a) }

        let incomeCat = Category(name: "Salary", type: "income", color: "green", icon: "dollarsign")
        let foodCat = Category(name: "Food", type: "expense", color: "orange", icon: "fork.knife")
        let transportCat = Category(name: "Transport", type: "expense", color: "blue", icon: "car")
        context.insert(incomeCat)
        context.insert(foodCat)
        context.insert(transportCat)

        let cal = Calendar.current
        let thisMonth = cal.component(.month, from: Date())
        let thisYear = cal.component(.year, from: Date())

        let t1 = Transaction(date: Date(), amount: 3500, currencyCode: "USD", type: "income", account: accounts[0], category: incomeCat, payee: "Employer", note: "Monthly")
        let t2 = Transaction(date: cal.date(byAdding: .day, value: -5, to: Date())!, amount: 85, currencyCode: "USD", type: "expense", account: accounts[0], category: foodCat, payee: "Grocery", note: "")
        let t3 = Transaction(date: cal.date(byAdding: .day, value: -10, to: Date())!, amount: 45, currencyCode: "USD", type: "expense", account: accounts[0], category: transportCat, payee: "Gas", note: "")
        context.insert(t1)
        context.insert(t2)
        context.insert(t3)

        let b1 = Budget(category: foodCat, month: thisMonth, year: thisYear, limitAmount: 400)
        let b2 = Budget(category: transportCat, month: thisMonth, year: thisYear, limitAmount: 150)
        context.insert(b1)
        context.insert(b2)

        let inv1 = Investment(assetName: "Apple Inc", ticker: "AAPL", assetType: "stock", units: 10, costBasis: 1500, currentPrice: 185)
        let inv2 = Investment(assetName: "Bitcoin", ticker: "BTC", assetType: "crypto", units: 0.05, costBasis: 2000, currentPrice: 42000)
        context.insert(inv1)
        context.insert(inv2)

        try? context.save()
    }

    @MainActor static func containerWithSeed() -> ModelContainer {
        let c = inMemoryContainer
        seed(context: c.mainContext)
        return c
    }
}
