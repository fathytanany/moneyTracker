//
//  BalanceCalculator.swift
//  BudgetFlowLite
//
//  Account balance = openingBalance + income - expense ± transfers.
//  Transfers: from-account debited, to-account credited (same amount or converted).
//  Investments are never included in account balances.
//

import Foundation
import SwiftData

enum BalanceCalculator {

    /// Balance for the given account in its own currency.
    static func balance(for account: Account, transactions: [Transaction], exchangeRate: (Double, String, String) -> Double) -> Double {
        var balance = account.openingBalance
        let accountId = account.id

        for t in transactions {
            if t.account.id == accountId {
                switch t.type {
                case "income":
                    let amount = exchangeRate(t.amount, t.currencyCode, account.currencyCode)
                    balance += amount
                case "expense":
                    let amount = exchangeRate(t.amount, t.currencyCode, account.currencyCode)
                    balance -= amount
                case "transfer":
                    if t.transferToAccount?.id == accountId {
                        balance += exchangeRate(t.amount, t.currencyCode, account.currencyCode)
                    } else {
                        balance -= exchangeRate(t.amount, t.currencyCode, account.currencyCode)
                    }
                default:
                    break
                }
            }
            if t.transferToAccount?.id == accountId, t.type == "transfer" {
                balance += exchangeRate(t.amount, t.currencyCode, account.currencyCode)
            }
        }
        return balance
    }

    /// Balance for account using ExchangeRateService for cross-currency.
    static func balance(for account: Account, transactions: [Transaction]) -> Double {
        balance(for: account, transactions: transactions) { amount, from, to in
            ExchangeRateService.convert(amount: amount, from: from, to: to)
        }
    }
}
