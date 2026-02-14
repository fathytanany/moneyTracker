//
//  MainTabView.swift
//  BudgetFlowLite
//
//  TabView with 6 tabs: Dashboard, Transactions, Accounts, Budgets, Investments, Settings.
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Dashboard", systemImage: "chart.pie") }
            TransactionsListView()
                .tabItem { Label("Transactions", systemImage: "list.bullet") }
            AccountsListView()
                .tabItem { Label("Accounts", systemImage: "creditcard") }
            BudgetsListView()
                .tabItem { Label("Budgets", systemImage: "chart.bar") }
            InvestmentsListView()
                .tabItem { Label("Investments", systemImage: "chart.line.uptrend.xyaxis") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
        .onAppear {
            RecurringProcessor.processRecurring(context: modelContext)
        }
    }
}

#Preview {
    MainTabView()
        .modelContainer(PreviewData.containerWithSeed())
}
