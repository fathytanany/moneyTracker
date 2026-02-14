//
//  SettingsView.swift
//  BudgetFlowLite
//
//  Primary currency picker and dark mode toggle. Applied via preferredColorScheme.
//

import SwiftUI

struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()
    @AppStorage("darkMode") private var darkMode = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Currency") {
                    Picker("Primary Currency", selection: Binding(
                        get: { viewModel.primaryCurrency },
                        set: { viewModel.primaryCurrency = $0 }
                    )) {
                        ForEach(viewModel.currencyOptions, id: \.self) { code in
                            Text(code).tag(code)
                        }
                    }
                }
                Section("Appearance") {
                    Toggle("Dark Mode", isOn: $darkMode)
                }
            }
            .navigationTitle("Settings")
        }
        .preferredColorScheme(darkMode ? .dark : .light)
    }
}

#Preview {
    SettingsView()
}
