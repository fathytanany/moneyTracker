//
//  ProgressBarView.swift
//  BudgetFlowLite
//
//  Budget progress: progress = spent/limit. Red when exceeding limit (> 100%).
//

import SwiftUI

struct ProgressBarView: View {
    let progress: Double // spent / limit, can be > 1
    let percentage: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color(.tertiarySystemFill))
                    .frame(height: 8)
                RoundedRectangle(cornerRadius: 4)
                    .fill(progress > 1 ? Color.red : Color.accentColor)
                    .frame(width: min(CGFloat(progress), 1.0) * geo.size.width, height: 8)
            }
        }
        .frame(height: 8)
    }
}
