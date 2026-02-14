//
//  BudgetFormSheet.swift
//  BudgetFlowLite
//
//  Add/Edit budget: category, month, year, limit amount.
//

import SwiftUI
import SwiftData

struct BudgetFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \Category.name) private var categories: [Category]

    var budget: Budget?
    var onSave: () -> Void = {}

    @State private var selectedCategoryId: UUID?
    @State private var month: Int = Calendar.current.component(.month, from: Date())
    @State private var year: Int = Calendar.current.component(.year, from: Date())
    @State private var limitAmount: String = ""

    private var expenseCategories: [Category] {
        categories.filter { $0.type == "expense" }
    }

    private var validYearRange: [Int] {
        let y = Calendar.current.component(.year, from: Date())
        return Array((y - 2)...(y + 2))
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Category", selection: $selectedCategoryId) {
                    Text("Select").tag(nil as UUID?)
                    ForEach(expenseCategories, id: \.id) { c in
                        Text(c.name).tag(c.id as UUID?)
                    }
                }
                Picker("Month", selection: $month) {
                    ForEach(1...12, id: \.self) { m in
                        Text(monthName(m)).tag(m)
                    }
                }
                Picker("Year", selection: $year) {
                    ForEach(validYearRange, id: \.self) { y in
                        Text(String(y)).tag(y)
                    }
                }
                TextField("Limit Amount", text: $limitAmount)
                    .keyboardType(.decimalPad)
            }
            .navigationTitle(budget == nil ? "New Budget" : "Edit Budget")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save(); dismiss() }
                        .disabled(selectedCategoryId == nil || limitAmount.isEmpty)
                }
            }
            .onAppear {
                if year == 0 { year = Calendar.current.component(.year, from: Date()) }
                loadBudget()
            }
        }
    }

    private func monthName(_ m: Int) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM"
        var comp = DateComponents()
        comp.month = m
        return (Calendar.current.date(from: comp).map { formatter.string(from: $0) }) ?? "\(m)"
    }

    private func loadBudget() {
        guard let b = budget else { return }
        selectedCategoryId = b.category.id
        month = b.month
        year = b.year
        limitAmount = String(b.limitAmount)
    }

    private func save() {
        guard let catId = selectedCategoryId,
              let category = categories.first(where: { $0.id == catId }),
              let limit = Double(limitAmount.trimmingCharacters(in: .whitespaces)), limit > 0 else { return }
        if let b = budget {
            b.category = category
            b.month = month
            b.year = year
            b.limitAmount = limit
        } else {
            let b = Budget(category: category, month: month, year: year, limitAmount: limit)
            modelContext.insert(b)
        }
        try? modelContext.save()
        onSave()
    }
}
