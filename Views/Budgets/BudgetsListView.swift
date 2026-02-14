//
//  BudgetsListView.swift
//  BudgetFlowLite
//
//  List budgets with progress bar and percentage; red when over limit.
//

import SwiftUI
import SwiftData

struct BudgetsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var budgets: [Budget]
    @Query(sort: \Transaction.date) private var transactions: [Transaction]

    @State private var showForm = false
    @State private var editingBudget: Budget?

    private var progressList: [BudgetsViewModel.BudgetProgress] {
        BudgetsViewModel.allProgress(budgets: budgets, transactions: transactions)
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(progressList, id: \.budget.id) { prog in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(prog.budget.category.name)
                                .font(.headline)
                            Spacer()
                            Text("\(Int(prog.percentage))%")
                                .font(.subheadline)
                                .foregroundStyle(prog.isOver ? .red : .primary)
                        }
                        Text("\(formatCurrency(prog.spent)) / \(formatCurrency(prog.budget.limitAmount))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ProgressBarView(progress: prog.budget.limitAmount > 0 ? prog.spent / prog.budget.limitAmount : 0, percentage: prog.percentage)
                    }
                    .padding(.vertical, 4)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editingBudget = prog.budget
                        showForm = true
                    }
                }
                .onDelete(perform: deleteBudgets)
            }
            .navigationTitle("Budgets")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { editingBudget = nil; showForm = true } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showForm) {
                BudgetFormSheet(budget: editingBudget) {
                    editingBudget = nil
                }
            }
            .onChange(of: showForm) { _, visible in
                if !visible { editingBudget = nil }
            }
        }
    }

    private func formatCurrency(_ value: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.currencyCode = ExchangeRateService.primaryCurrency
        return f.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    private func deleteBudgets(at offsets: IndexSet) {
        for i in offsets {
            modelContext.delete(progressList[i].budget)
        }
        try? modelContext.save()
    }
}

#Preview {
    BudgetsListView()
        .modelContainer(PreviewData.containerWithSeed())
}
