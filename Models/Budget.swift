//
//  Budget.swift
//  BudgetFlowLite
//
//  SwiftData model: monthly limit for a category.
//  Spent = sum of expense transactions in that category for month/year; progress = spent/limitAmount.
//

import Foundation
import SwiftData

@Model
final class Budget {
    var id: UUID
    var category: Category
    var month: Int
    var year: Int
    var limitAmount: Double

    init(
        id: UUID = UUID(),
        category: Category,
        month: Int,
        year: Int,
        limitAmount: Double
    ) {
        self.id = id
        self.category = category
        self.month = month
        self.year = year
        self.limitAmount = limitAmount
    }
}
