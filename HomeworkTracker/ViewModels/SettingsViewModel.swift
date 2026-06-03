import Combine
import Foundation

@MainActor
final class SettingsViewModel: ObservableObject {
    private enum DefaultsKey {
        static let isDarkMode = "settings.isDarkMode"
    }

    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: DefaultsKey.isDarkMode)
        }
    }

    @Published var apiKey: String {
        didSet {
            if apiKey.isEmpty {
                KeychainService.deleteAPIKey()
            } else {
                KeychainService.saveAPIKey(apiKey)
            }
        }
    }

    init() {
        isDarkMode = UserDefaults.standard.bool(forKey: DefaultsKey.isDarkMode)
        apiKey = KeychainService.readAPIKey()
    }

    func refreshAPIKey() {
        apiKey = KeychainService.readAPIKey()
    }

    func clearAPIKey() {
        apiKey = ""
        KeychainService.deleteAPIKey()
    }
}
