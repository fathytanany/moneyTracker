# BudgetFlowLite

iOS 17+ SwiftUI app for budgeting and tracking finances. Built with **MVVM**, **SwiftData**, and **Swift Charts**. No third-party dependencies.

## Requirements

- Xcode 15+
- iOS 17.0+ deployment target

## How to Run

1. Open `BudgetFlowLite.xcodeproj` in Xcode (from the folder that contains the `.xcodeproj`).
2. Select an iOS Simulator (e.g. iPhone 16).
3. Press **Run** (⌘R).

On first launch, sample data is seeded in Debug so you can explore the app immediately.

## Structure

- **Models/** – SwiftData `@Model` types: Account, Category, Transaction, RecurringRule, Budget, Investment.
- **Services/** – ExchangeRateService (static rates + primary currency), RecurringProcessor (due recurring transactions), BalanceCalculator (account balance).
- **ViewModels/** – Presentation logic and derived data for each tab.
- **Views/** – Tab views, lists, and add/edit sheets.
- **Components/** – CardView, ProgressBarView, CurrencyAmountLabel.
- **Preview/** – PreviewData for SwiftUI previews and debug seed.

## Features

- **Dashboard:** Net worth, monthly income vs expense chart, top spending categories, investment P/L summary (investments do not affect net worth or budgets).
- **Transactions:** Filter by account/category, swipe to delete, add/edit with optional recurring rules.
- **Accounts:** Balances in account currency with conversion to primary currency.
- **Budgets:** Monthly limits per category with progress bars (red when over limit).
- **Investments:** Portfolio value and P/L; add/edit assets (stock, crypto, fund).
- **Settings:** Primary currency and dark mode toggle.
