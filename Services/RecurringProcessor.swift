//
//  RecurringProcessor.swift
//  BudgetFlowLite
//
//  On app launch: fetch RecurringRule where nextExecutionDate <= today, create Transaction
//  copy from template, advance nextExecutionDate by one interval, save.
//

import Foundation
import SwiftData

enum RecurringProcessor {

    static func processRecurring(context: ModelContext) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        let descriptor = FetchDescriptor<RecurringRule>(
            predicate: #Predicate<RecurringRule> { rule in
                rule.nextExecutionDate <= today
            }
        )

        guard let rules = try? context.fetch(descriptor) else { return }

        for rule in rules {
            guard let template = rule.transaction else { continue }

            let newDate = rule.nextExecutionDate
            let newTransaction = Transaction(
                id: UUID(),
                date: newDate,
                amount: template.amount,
                currencyCode: template.currencyCode,
                type: template.type,
                account: template.account,
                category: template.category,
                transferToAccount: template.transferToAccount,
                payee: template.payee,
                note: template.note,
                isRecurring: false,
                recurringRule: nil
            )
            context.insert(newTransaction)

            if let next = nextExecutionDate(from: rule.nextExecutionDate, frequency: rule.frequency, interval: rule.interval) {
                rule.nextExecutionDate = next
            }
        }
        try? context.save()
    }

    private static func nextExecutionDate(from date: Date, frequency: String, interval: Int) -> Date? {
        let calendar = Calendar.current
        switch frequency {
        case "daily":
            return calendar.date(byAdding: .day, value: interval, to: date)
        case "weekly":
            return calendar.date(byAdding: .weekOfYear, value: interval, to: date)
        case "monthly":
            return calendar.date(byAdding: .month, value: interval, to: date)
        case "yearly":
            return calendar.date(byAdding: .year, value: interval, to: date)
        default:
            return calendar.date(byAdding: .month, value: 1, to: date)
        }
    }
}
