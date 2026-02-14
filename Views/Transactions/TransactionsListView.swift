//
//  TransactionsListView.swift
//  BudgetFlowLite
//
//  List with filter by account/category/date, swipe to delete, add/edit sheet.
//

import SwiftUI
import SwiftData

struct TransactionsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.date, order: .reverse) private var transactions: [Transaction]
    @Query(sort: \Account.name) private var accounts: [Account]
    @Query(sort: \Category.name) private var categories: [Category]

    @State private var viewModel = TransactionsViewModel()
    @State private var showForm = false
    @State private var editingTransaction: Transaction?

    private var filteredList: [Transaction] {
        viewModel.filtered(transactions)
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Filters") {
                    Picker("Account", selection: $viewModel.selectedAccountId) {
                        Text("All").tag(nil as UUID?)
                        ForEach(accounts, id: \.id) { a in
                            Text(a.name).tag(a.id as UUID?)
                        }
                    }
                    Picker("Category", selection: $viewModel.selectedCategoryId) {
                        Text("All").tag(nil as UUID?)
                        ForEach(categories, id: \.id) { c in
                            Text(c.name).tag(c.id as UUID?)
                        }
                    }
                }
                ForEach(filteredList, id: \.id) { t in
                    TransactionRowView(transaction: t)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingTransaction = t
                            showForm = true
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                delete(t)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .navigationTitle("Transactions")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { editingTransaction = nil; showForm = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showForm) {
                TransactionFormSheet(transaction: editingTransaction) {
                    editingTransaction = nil
                }
            }
            .onChange(of: showForm) { _, visible in
                if !visible { editingTransaction = nil }
            }
        }
    }

    private func delete(_ t: Transaction) {
        if let rule = t.recurringRule {
            modelContext.delete(rule)
        }
        modelContext.delete(t)
        try? modelContext.save()
    }
}

struct TransactionRowView: View {
    let transaction: Transaction

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(transaction.category?.name ?? transaction.type)
                    .font(.headline)
                Spacer()
                Text(formatAmount(transaction.amount, transaction.type))
                    .font(.subheadline.bold())
                    .foregroundStyle(transaction.type == "expense" ? .red : (transaction.type == "income" ? .green : .primary))
            }
            Text(transaction.payee.isEmpty ? transaction.account.name : transaction.payee)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(transaction.date, style: .date)
                .font(.caption2)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }

    private func formatAmount(_ value: Double, _ type: String) -> String {
        let prefix = type == "expense" ? "-" : (type == "income" ? "+" : "")
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = transaction.currencyCode
        return prefix + (f.string(from: NSNumber(value: value)) ?? "\(value)")
    }
}

#Preview {
    TransactionsListView()
        .modelContainer(PreviewData.containerWithSeed())
}
