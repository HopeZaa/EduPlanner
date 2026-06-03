import CoreData
import SwiftUI

@main
struct HomeworkTrackerApp: App {
    @StateObject private var settingsViewModel = SettingsViewModel()
    private let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(settingsViewModel)
                .preferredColorScheme(settingsViewModel.isDarkMode ? .dark : .light)
        }
    }
}
