//
//  BudgetsViewModel.swift
//  BudgetFlowLite
//
//  For each budget: spent = sum of expense transactions in category for month/year.
//  Progress = spent/limit; isOver when spent > limit (red bar).
//

import Foundation
import SwiftData

struct BudgetsViewModel {

    struct BudgetProgress {
        let budget: Budget
        let spent: Double
        let percentage: Double
        let isOver: Bool
    }

    static func progress(for budget: Budget, transactions: [Transaction]) -> BudgetProgress {
        let cal = Calendar.current
        let spent = transactions
            .filter { t in
                t.type == "expense"
                    && t.category?.id == budget.category.id
                    && cal.component(.month, from: t.date) == budget.month
                    && cal.component(.year, from: t.date) == budget.year
            }
            .reduce(0) { $0 + $1.amount }
        let limit = budget.limitAmount
        let percentage = limit > 0 ? (spent / limit) * 100 : 0
        return BudgetProgress(budget: budget, spent: spent, percentage: percentage, isOver: spent > limit)
    }

    static func allProgress(budgets: [Budget], transactions: [Transaction]) -> [BudgetProgress] {
        budgets.map { progress(for: $0, transactions: transactions) }
    }
}
