//
//  TransactionsViewModel.swift
//  BudgetFlowLite
//
//  Filtering and sorting for transaction list. Delete and add/edit via ModelContext in view.
//

import Foundation
import SwiftData

@Observable
final class TransactionsViewModel {
    var selectedAccountId: UUID?
    var selectedCategoryId: UUID?
    var dateRange: ClosedRange<Date>?
    var sortOrder: SortOrder = .dateDesc

    enum SortOrder { case dateAsc, dateDesc }

    func filtered(_ transactions: [Transaction]) -> [Transaction] {
        var list = transactions
        if let aid = selectedAccountId {
            list = list.filter { $0.account.id == aid }
        }
        if let cid = selectedCategoryId {
            list = list.filter { $0.category?.id == cid }
        }
        if let range = dateRange {
            list = list.filter { range.contains($0.date) }
        }
        switch sortOrder {
        case .dateAsc: list.sort { $0.date < $1.date }
        case .dateDesc: list.sort { $0.date > $1.date }
        }
        return list
    }
}
