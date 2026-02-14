//
//  Transaction.swift
//  BudgetFlowLite
//
//  SwiftData model: income, expense, or transfer.
//  For transfers: account = "from", transferToAccount = "to"; amount is positive.
//  BalanceCalculator: from-account minus amount, to-account plus amount (converted if needed).
//

import Foundation
import SwiftData

@Model
final class Transaction {
    var id: UUID
    var date: Date
    var amount: Double
    var currencyCode: String
    var type: String // income, expense, transfer
    var account: Account
    var category: Category?
    var transferToAccount: Account?
    var payee: String
    var note: String
    var isRecurring: Bool
    var recurringRule: RecurringRule?

    init(
        id: UUID = UUID(),
        date: Date,
        amount: Double,
        currencyCode: String,
        type: String,
        account: Account,
        category: Category? = nil,
        transferToAccount: Account? = nil,
        payee: String = "",
        note: String = "",
        isRecurring: Bool = false,
        recurringRule: RecurringRule? = nil
    ) {
        self.id = id
        self.date = date
        self.amount = amount
        self.currencyCode = currencyCode
        self.type = type
        self.account = account
        self.category = category
        self.transferToAccount = transferToAccount
        self.payee = payee
        self.note = note
        self.isRecurring = isRecurring
        self.recurringRule = recurringRule
    }

    static let types = ["income", "expense", "transfer"]
}
