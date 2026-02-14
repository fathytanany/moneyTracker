//
//  Category.swift
//  BudgetFlowLite
//
//  SwiftData model: category for income or expense.
//  Many transactions can reference one category; used in budgets and spending charts.
//

import Foundation
import SwiftData

@Model
final class Category {
    var id: UUID
    var name: String
    var type: String // income, expense
    var color: String // hex or system color name
    var icon: String

    init(
        id: UUID = UUID(),
        name: String,
        type: String,
        color: String,
        icon: String
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.color = color
        self.icon = icon
    }

    static let types = ["income", "expense"]
}
