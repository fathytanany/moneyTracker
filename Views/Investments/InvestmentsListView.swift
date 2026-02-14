//
//  InvestmentsListView.swift
//  BudgetFlowLite
//
//  Portfolio total, total P/L, list of assets with units, cost basis, current price, gain/loss (green/red).
//

import SwiftUI
import SwiftData

struct InvestmentsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Investment.assetName) private var investments: [Investment]

    @State private var showForm = false
    @State private var editingInvestment: Investment?

    private var portfolioTotal: Double {
        InvestmentsViewModel.portfolioTotal(investments: investments)
    }
    private var totalPL: Double {
        InvestmentsViewModel.totalProfitLoss(investments: investments)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Portfolio Value")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Text(formatCurrency(portfolioTotal))
                            .font(.title2.bold())
                        Text("P/L: \(formatCurrency(totalPL))")
                            .font(.subheadline)
                            .foregroundStyle(totalPL >= 0 ? .green : .red)
                    }
                    .padding(.vertical, 4)
                }
                ForEach(investments, id: \.id) { inv in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(inv.assetName)
                                .font(.headline)
                            Spacer()
                            Text(inv.assetType.capitalized)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Text("\(inv.units) @ \(formatCurrency(inv.currentPrice))")
                            .font(.caption)
                        HStack {
                            Text("Cost: \(formatCurrency(inv.costBasis))")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                            Spacer()
                            Text("\(inv.investmentProfitLoss >= 0 ? "+" : "")\(formatCurrency(inv.investmentProfitLoss))")
                                .font(.subheadline.bold())
                                .foregroundStyle(inv.investmentProfitLoss >= 0 ? .green : .red)
                        }
                    }
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editingInvestment = inv
                        showForm = true
                    }
                }
                .onDelete(perform: deleteInvestments)
            }
            .navigationTitle("Investments")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { editingInvestment = nil; showForm = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showForm) {
                InvestmentFormSheet(investment: editingInvestment) {
                    editingInvestment = nil
                }
            }
            .onChange(of: showForm) { _, visible in
                if !visible { editingInvestment = nil }
            }
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = ExchangeRateService.primaryCurrency
        return f.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    private func deleteInvestments(at offsets: IndexSet) {
        for i in offsets {
            modelContext.delete(investments[i])
        }
        try? modelContext.save()
    }
}

#Preview {
    InvestmentsListView()
        .modelContainer(PreviewData.containerWithSeed())
}
