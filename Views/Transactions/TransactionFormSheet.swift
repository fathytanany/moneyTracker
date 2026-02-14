//
//  TransactionFormSheet.swift
//  BudgetFlowLite
//
//  Add/Edit transaction: account, category, date, amount, type, payee, note, recurring.
//

import SwiftUI
import SwiftData

struct TransactionFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Account.name) private var accounts: [Account]
    @Query(sort: \Category.name) private var categories: [Category]

    var transaction: Transaction?
    var onSave: () -> Void = {}

    @State private var selectedAccountId: UUID?
    @State private var selectedCategoryId: UUID?
    @State private var date: Date = Date()
    @State private var amount: String = ""
    @State private var currencyCode: String = "USD"
    @State private var type: String = "expense"
    @State private var payee: String = ""
    @State private var note: String = ""
    @State private var isRecurring: Bool = false
    @State private var recurringFrequency: String = "monthly"
    @State private var recurringInterval: Int = 1
    @State private var recurringNextDate: Date = Date()
    @State private var transferToAccountId: UUID?

    private var isTransfer: Bool { type == "transfer" }

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    Picker("Account", selection: $selectedAccountId) {
                        Text("Select").tag(nil as UUID?)
                        ForEach(accounts, id: \.id) { a in
                            Text(a.name).tag(a.id as UUID?)
                        }
                    }
                    if isTransfer {
                        Picker("To Account", selection: $transferToAccountId) {
                            Text("Select").tag(nil as UUID?)
                            ForEach(accounts.filter { $0.id != selectedAccountId }, id: \.id) { a in
                                Text(a.name).tag(a.id as UUID?)
                            }
                        }
                    }
                }
                Section("Type & Category") {
                    Picker("Type", selection: $type) {
                        ForEach(Transaction.types, id: \.self) { t in
                            Text(t.capitalized).tag(t)
                        }
                    }
                    .pickerStyle(.segmented)
                    if type != "transfer" {
                        Picker("Category", selection: $selectedCategoryId) {
                            Text("None").tag(nil as UUID?)
                            ForEach(categories.filter { $0.type == type }, id: \.id) { c in
                                Text(c.name).tag(c.id as UUID?)
                            }
                        }
                    }
                }
                Section("Amount") {
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    Picker("Currency", selection: $currencyCode) {
                        ForEach(ExchangeRateService.supportedCurrencyCodes, id: \.self) { c in
                            Text(c).tag(c)
                        }
                    }
                }
                Section("Date & Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Payee", text: $payee)
                    TextField("Note", text: $note)
                }
                Section("Recurring") {
                    Toggle("Recurring", isOn: $isRecurring)
                    if isRecurring {
                        Picker("Frequency", selection: $recurringFrequency) {
                            ForEach(RecurringRule.frequencies, id: \.self) { f in
                                Text(f.capitalized).tag(f)
                            }
                        }
                        Stepper("Interval: \(recurringInterval)", value: $recurringInterval, in: 1...12)
                        DatePicker("Next", selection: $recurringNextDate, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle(transaction == nil ? "New Transaction" : "Edit Transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(); dismiss() }
                        .disabled(selectedAccountId == nil || amount.isEmpty || (isTransfer && transferToAccountId == nil))
                }
            }
            .onAppear { loadTransaction() }
        }
    }

    private func loadTransaction() {
        guard let t = transaction else {
            if selectedAccountId == nil, let first = accounts.first { selectedAccountId = first.id }
            return
        }
        selectedAccountId = t.account.id
        selectedCategoryId = t.category?.id
        date = t.date
        amount = String(t.amount)
        currencyCode = t.currencyCode
        type = t.type
        payee = t.payee
        note = t.note
        isRecurring = t.isRecurring
        transferToAccountId = t.transferToAccount?.id
        if let rule = t.recurringRule {
            recurringFrequency = rule.frequency
            recurringInterval = rule.interval
            recurringNextDate = rule.nextExecutionDate
        }
    }

    private func save() {
        guard let accountId = selectedAccountId,
              let account = accounts.first(where: { $0.id == accountId }),
              let amt = Double(amount.trimmingCharacters(in: .whitespaces)), amt > 0 else { return }

        if let t = transaction {
            t.date = date
            t.amount = amt
            t.currencyCode = currencyCode
            t.type = type
            t.account = account
            t.category = type != "transfer" ? categories.first(where: { $0.id == selectedCategoryId }) : nil
            t.transferToAccount = isTransfer ? accounts.first(where: { $0.id == transferToAccountId }) : nil
            t.payee = payee
            t.note = note
            t.isRecurring = isRecurring
            if isRecurring {
                if let rule = t.recurringRule {
                    rule.frequency = recurringFrequency
                    rule.interval = recurringInterval
                    rule.nextExecutionDate = recurringNextDate
                } else {
                    let rule = RecurringRule(frequency: recurringFrequency, interval: recurringInterval, nextExecutionDate: recurringNextDate)
                    rule.transaction = t
                    t.recurringRule = rule
                    modelContext.insert(rule)
                }
            } else if t.recurringRule != nil {
                modelContext.delete(t.recurringRule!)
                t.recurringRule = nil
            }
        } else {
            var recurringRule: RecurringRule?
            if isRecurring {
                recurringRule = RecurringRule(frequency: recurringFrequency, interval: recurringInterval, nextExecutionDate: recurringNextDate)
                modelContext.insert(recurringRule!)
            }
            let cat = type != "transfer" ? categories.first(where: { $0.id == selectedCategoryId }) : nil
            let toAccount = isTransfer ? accounts.first(where: { $0.id == transferToAccountId }) : nil
            let t = Transaction(
                date: date,
                amount: amt,
                currencyCode: currencyCode,
                type: type,
                account: account,
                category: cat,
                transferToAccount: toAccount,
                payee: payee,
                note: note,
                isRecurring: isRecurring,
                recurringRule: recurringRule
            )
            recurringRule?.transaction = t
            modelContext.insert(t)
        }
        try? modelContext.save()
        onSave()
    }
}
