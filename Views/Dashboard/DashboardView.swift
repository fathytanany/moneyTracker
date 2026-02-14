//
//  DashboardView.swift
//  BudgetFlowLite
//
//  Net worth card, monthly income vs expense chart, top spending categories, investment P/L card.
//

import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Query(sort: \Account.name) private var accounts: [Account]
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @Query private var investments: [Investment]

    private var primaryCurrency: String { ExchangeRateService.primaryCurrency }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    netWorthCard
                    monthlyChartCard
                    topCategoriesCard
                    investmentCard
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .background(Color(.systemGroupedBackground))
        }
    }

    private var netWorthCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 4) {
                Text("Net Worth")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(formatCurrency(DashboardViewModel.netWorth(accounts: accounts, transactions: transactions)))
                    .font(.title2.bold())
            }
        }
    }

    private var monthlyChartCard: some View {
        let data = DashboardViewModel.monthlyIncomeExpenseData(transactions: transactions)
        return CardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Monthly Income vs Expense")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Chart {
                    ForEach(Array(data.enumerated()), id: \.offset) { _, item in
                        BarMark(x: .value("Month", item.month), y: .value("Income", item.income))
                            .foregroundStyle(.green)
                        BarMark(x: .value("Month", item.month), y: .value("Expense", item.expense))
                            .foregroundStyle(.red)
                    }
                }
                .chartYAxisLabel("Amount")
                .frame(height: 180)
            }
        }
    }

    private var topCategoriesCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Top Spending Categories")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                let data = DashboardViewModel.topSpendingCategories(transactions: transactions)
                if data.isEmpty {
                    Text("No expense data")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Chart(data, id: \.name) { item in
                        BarMark(x: .value("Amount", item.amount), y: .value("Category", item.name))
                            .foregroundStyle(.orange)
                    }
                    .chartXAxisLabel("Spent")
                    .frame(height: min(120, CGFloat(data.count) * 28))
                }
            }
        }
    }

    private var investmentCard: some View {
        CardView {
            VStack(alignment: .leading, spacing: 4) {
                Text("Investments (P/L summary)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                let (totalValue, totalPL) = DashboardViewModel.investmentSummary(investments: investments)
                Text("Portfolio: \(formatCurrency(totalValue))")
                    .font(.headline)
                Text("P/L: \(formatCurrency(totalPL))")
                    .font(.subheadline)
                    .foregroundStyle(totalPL >= 0 ? .green : .red)
            }
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = primaryCurrency
        return f.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

#Preview {
    DashboardView()
        .modelContainer(PreviewData.containerWithSeed())
}
