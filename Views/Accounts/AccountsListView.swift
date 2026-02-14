//
//  AccountsListView.swift
//  BudgetFlowLite
//
//  List accounts with balance in account currency and converted to primary below.
//

import SwiftUI
import SwiftData

struct AccountsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Account.name) private var accounts: [Account]
    @Query(sort: \Transaction.date) private var transactions: [Transaction]

    @State private var showForm = false
    @State private var editingAccount: Account?

    var body: some View {
        NavigationStack {
            List {
                ForEach(accounts, id: \.id) { account in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(account.name)
                                .font(.headline)
                            Spacer()
                            Text(account.type.capitalized)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        CurrencyAmountLabel(
                            amount: AccountsViewModel.balance(for: account, transactions: transactions),
                            currencyCode: account.currencyCode,
                            showConverted: true
                        )
                    }
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editingAccount = account
                        showForm = true
                    }
                }
                .onDelete(perform: deleteAccounts)
            }
            .navigationTitle("Accounts")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { editingAccount = nil; showForm = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showForm) {
                AccountFormSheet(account: editingAccount) {
                    editingAccount = nil
                }
            }
            .onChange(of: showForm) { _, visible in
                if !visible { editingAccount = nil }
            }
        }
    }

    private func deleteAccounts(at offsets: IndexSet) {
        for i in offsets {
            modelContext.delete(accounts[i])
        }
        try? modelContext.save()
    }
}

#Preview {
    AccountsListView()
        .modelContainer(PreviewData.containerWithSeed())
}
