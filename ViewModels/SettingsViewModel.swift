//
//  SettingsViewModel.swift
//  BudgetFlowLite
//
//  Primary currency (UserDefaults via ExchangeRateService) and dark mode toggle.
//

import Foundation
import SwiftUI

@Observable
final class SettingsViewModel {
    var primaryCurrency: String {
        get { ExchangeRateService.primaryCurrency }
        set { ExchangeRateService.primaryCurrency = newValue }
    }

    var isDarkMode: Bool {
        get { UserDefaults.standard.bool(forKey: "darkMode") }
        set { UserDefaults.standard.set(newValue, forKey: "darkMode") }
    }

    var currencyOptions: [String] {
        ExchangeRateService.supportedCurrencyCodes
    }
}
