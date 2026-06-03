import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var settingsViewModel: SettingsViewModel

    @State private var isAPIKeyVisible = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Theme Selection") {
                    Toggle("Dark Mode", isOn: $settingsViewModel.isDarkMode)
                }

                Section("Gemini API Key") {
                    HStack(spacing: 10) {
                        Group {
                            if isAPIKeyVisible {
                                TextField("Gemini API Key", text: $settingsViewModel.apiKey)
                            } else {
                                SecureField("Gemini API Key", text: $settingsViewModel.apiKey)
                            }
                        }
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                        Button {
                            isAPIKeyVisible.toggle()
                        } label: {
                            Image(systemName: isAPIKeyVisible ? "eye.slash" : "eye")
                                .font(.headline)
                                .frame(width: 34, height: 34)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isAPIKeyVisible ? "Hide API Key" : "Show API Key")
                    }

                    Button(role: .destructive) {
                        settingsViewModel.clearAPIKey()
                        isAPIKeyVisible = false
                    } label: {
                        Label("Clear API Key", systemImage: "trash")
                    }
                    .disabled(settingsViewModel.apiKey.isEmpty)

                    Text("The key is stored on this device and can be updated anytime.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                isAPIKeyVisible = false
                settingsViewModel.refreshAPIKey()
            }
        }
    }
}
