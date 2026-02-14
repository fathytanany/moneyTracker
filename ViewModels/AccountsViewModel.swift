//
//  AccountsViewModel.swift
//  BudgetFlowLite
//
//  Balance per account via BalanceCalculator; converted value via ExchangeRateService.
//

import Foundation
import SwiftData

struct AccountsViewModel {

    static func balance(for account: Account, transactions: [Transaction]) -> Double {
        BalanceCalculator.balance(for: account, transactions: transactions)
    }

    static func balanceInPrimary(for account: Account, transactions: [Transaction]) -> Double {
        let balance = balance(for: account, transactions: transactions)
        return ExchangeRateService.convertToPrimary(amount: balance, from: account.currencyCode)
    }
}
