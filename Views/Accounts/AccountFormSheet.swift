//
//  AccountFormSheet.swift
//  BudgetFlowLite
//
//  Add/Edit account: name, type, currency, opening balance.
//

import SwiftUI
import SwiftData

struct AccountFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var account: Account?
    var onSave: () -> Void = {}

    @State private var name: String = ""
    @State private var type: String = "bank"
    @State private var currencyCode: String = "USD"
    @State private var openingBalance: String = "0"

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                Picker("Type", selection: $type) {
                    ForEach(Account.types, id: \.self) { t in
                        Text(t.capitalized).tag(t)
                    }
                }
                Picker("Currency", selection: $currencyCode) {
                    ForEach(ExchangeRateService.supportedCurrencyCodes, id: \.self) { c in
                        Text(c).tag(c)
                    }
                }
                TextField("Opening Balance", text: $openingBalance)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle(account == nil ? "New Account" : "Edit Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(); dismiss() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear { loadAccount() }
        }
    }

    private func loadAccount() {
        guard let a = account else { return }
        name = a.name
        type = a.type
        currencyCode = a.currencyCode
        openingBalance = String(a.openingBalance)
    }

    private func save() {
        let amt = Double(openingBalance.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)) ?? 0
        if let a = account {
            a.name = name.trimmingCharacters(in: .whitespaces)
            a.type = type
            a.currencyCode = currencyCode
            a.openingBalance = amt
        } else {
            let a = Account(name: name.trimmingCharacters(in: .whitespaces), type: type, currencyCode: currencyCode, openingBalance: amt)
            modelContext.insert(a)
        }
        try? modelContext.save()
        onSave()
    }
}
