//
//  BudgetFlowLiteApp.swift
//  BudgetFlowLite
//
//  App entry: ModelContainer for SwiftData, recurring processor on launch, optional seed in debug.
//

import SwiftUI
import SwiftData

@main
struct BudgetFlowLiteApp: App {
    @AppStorage("darkMode") private var darkMode = false
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Account.self,
            Category.self,
            Transaction.self,
            RecurringRule.self,
            Budget.self,
            Investment.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            #if DEBUG
            let descriptor = FetchDescriptor<Account>()
            if (try? container.mainContext.fetch(descriptor).isEmpty) == true {
                PreviewData.seed(context: container.mainContext)
            }
            #endif
            return container
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .preferredColorScheme(darkMode ? .dark : .light)
        }
        .modelContainer(sharedModelContainer)
    }
}
