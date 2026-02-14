//
//  RecurringRule.swift
//  BudgetFlowLite
//
//  SwiftData model: defines when to auto-generate a transaction from a template.
//  RecurringProcessor creates new Transaction copies and advances nextExecutionDate.
//

import Foundation
import SwiftData

@Model
final class RecurringRule {
    var frequency: String // daily, weekly, monthly, yearly
    var interval: Int
    var nextExecutionDate: Date

    // Optional inverse: the template transaction that owns this rule.
    // Omit @Relationship(inverse:) on Transaction to avoid circular refs.
    var transaction: Transaction?

    init(
        frequency: String,
        interval: Int,
        nextExecutionDate: Date
    ) {
        self.frequency = frequency
        self.interval = interval
        self.nextExecutionDate = nextExecutionDate
    }

    static let frequencies = ["daily", "weekly", "monthly", "yearly"]
}
