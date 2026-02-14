//
//  DashboardViewModel.swift
//  BudgetFlowLite
//
//  Derives net worth (accounts only), monthly income vs expense, top spending categories,
//  and investment P/L summary from fetched data. Investment does not affect net worth.
//

import Foundation
import SwiftData

struct DashboardViewModel {

    /// Net worth = sum of all account balances converted to primary currency. No investments.
    static func netWorth(accounts: [Account], transactions: [Transaction]) -> Double {
        let primary = ExchangeRateService.primaryCurrency
        return accounts.reduce(0) { sum, account in
            let balance = BalanceCalculator.balance(for: account, transactions: transactions)
            return sum + ExchangeRateService.convertToPrimary(amount: balance, from: account.currencyCode)
        }
    }

    /// (monthLabel, income, expense) for current and previous months for chart.
    static func monthlyIncomeExpenseData(transactions: [Transaction], monthsCount: Int = 6) -> [(month: String, income: Double, expense: Double)] {
        let cal = Calendar.current
        let now = Date()
        var result: [(String, Double, Double)] = []
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM"

        for offset in (0..<monthsCount).reversed() {
            guard let date = cal.date(byAdding: .month, value: -offset, to: now) else { continue }
            let month = cal.component(.month, from: date)
            let year = cal.component(.year, from: date)
            let income = transactions.filter { t in
                t.type == "income" && cal.component(.month, from: t.date) == month && cal.component(.year, from: t.date) == year
            }.reduce(0) { $0 + $1.amount }
            let expense = transactions.filter { t in
                t.type == "expense" && cal.component(.month, from: t.date) == month && cal.component(.year, from: t.date) == year
            }.reduce(0) { $0 + $1.amount }
            result.append((formatter.string(from: date), income, expense))
        }
        return result
    }

    /// Top spending categories: (name, amount) sorted by amount descending.
    static func topSpendingCategories(transactions: [Transaction], limit: Int = 5) -> [(name: String, amount: Double)] {
        let expenseByCategory = Dictionary(grouping: transactions.filter { $0.type == "expense" }, by: { $0.category?.name ?? "Uncategorized" })
        return expenseByCategory.map { ($0.key, $0.value.reduce(0) { $0 + $1.amount }) }
            .sorted { $0.1 > $1.1 }
            .prefix(limit)
            .map { ($0.0, $0.1) }
    }

    /// Portfolio total and total P/L from investments only.
    static func investmentSummary(investments: [Investment]) -> (totalValue: Double, totalPL: Double) {
        let totalValue = investments.reduce(0) { $0 + $1.investmentCurrentValue }
        let totalPL = investments.reduce(0) { $0 + $1.investmentProfitLoss }
        return (totalValue, totalPL)
    }
}
