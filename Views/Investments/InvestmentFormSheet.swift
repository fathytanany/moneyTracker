//
//  InvestmentFormSheet.swift
//  BudgetFlowLite
//
//  Add/Edit investment: asset name, ticker, type, units, cost basis, current price.
//

import SwiftUI
import SwiftData

struct InvestmentFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var investment: Investment?
    var onSave: () -> Void = {}

    @State private var assetName: String = ""
    @State private var ticker: String = ""
    @State private var assetType: String = "stock"
    @State private var units: String = ""
    @State private var costBasis: String = ""
    @State private var currentPrice: String = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Asset Name", text: $assetName)
                TextField("Ticker", text: $ticker)
                Picker("Type", selection: $assetType) {
                    ForEach(Investment.assetTypes, id: \.self) { t in
                        Text(t.capitalized).tag(t)
                    }
                }
                TextField("Units", text: $units)
                    .keyboardType(.decimalPad)
                TextField("Cost Basis", text: $costBasis)
                    .keyboardType(.decimalPad)
                TextField("Current Price", text: $currentPrice)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle(investment == nil ? "New Investment" : "Edit Investment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(); dismiss() }
                        .disabled(assetName.isEmpty || units.isEmpty || costBasis.isEmpty || currentPrice.isEmpty)
                }
            }
            .onAppear { loadInvestment() }
        }
    }

    private func loadInvestment() {
        guard let inv = investment else { return }
        assetName = inv.assetName
        ticker = inv.ticker
        assetType = inv.assetType
        units = String(inv.units)
        costBasis = String(inv.costBasis)
        currentPrice = String(inv.currentPrice)
    }

    private func save() {
        guard let u = Double(units.replacingOccurrences(of: ",", with: ".")),
              let cost = Double(costBasis.replacingOccurrences(of: ",", with: ".")),
              let price = Double(currentPrice.replacingOccurrences(of: ",", with: ".")) else { return }
        if let inv = investment {
            inv.assetName = assetName.trimmingCharacters(in: .whitespaces)
            inv.ticker = ticker.trimmingCharacters(in: .whitespaces)
            inv.assetType = assetType
            inv.units = u
            inv.costBasis = cost
            inv.currentPrice = price
            inv.lastUpdated = Date()
        } else {
            let inv = Investment(
                assetName: assetName.trimmingCharacters(in: .whitespaces),
                ticker: ticker.trimmingCharacters(in: .whitespaces),
                assetType: assetType,
                units: u,
                costBasis: cost,
                currentPrice: price
            )
            modelContext.insert(inv)
        }
        try? modelContext.save()
        onSave()
    }
}
