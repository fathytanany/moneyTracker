//
//  InvestmentsViewModel.swift
//  BudgetFlowLite
//
//  Portfolio total and total P/L; list of assets with gain/loss (green/red).
//

import Foundation
import SwiftData

struct InvestmentsViewModel {

    static func portfolioTotal(investments: [Investment]) -> Double {
        investments.reduce(0) { $0 + $1.investmentCurrentValue }
    }

    static func totalProfitLoss(investments: [Investment]) -> Double {
        investments.reduce(0) { $0 + $1.investmentProfitLoss }
    }
}
