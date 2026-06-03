import SwiftUI
import UIKit

enum MainTab {
    case homework
    case settings
}

private struct AppAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let primaryButtonTitle: String?
    let primaryAction: (() -> Void)?

    static func simple(title: String, message: String) -> AppAlert {
        AppAlert(title: title, message: message, primaryButtonTitle: nil, primaryAction: nil)
    }
}

struct MainShellView: View {
    @EnvironmentObject private var settingsViewModel: SettingsViewModel

    @State private var selectedTab: MainTab = .homework
    @State private var isShowingCreateOptions = false
    @State private var addSeed: AddHomeworkSeed?
    @State private var isShowingCamera = false
    @State private var isAnalyzingImage = false
    @State private var appAlert: AppAlert?

    private let geminiService = GeminiService()

    var body: some View {
        ZStack {
            Group {
                switch selectedTab {
                case .homework:
                    HomeworkListView()
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if isAnalyzingImage {
                analysisOverlay
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            CustomBottomNavigationBar(
                selectedTab: $selectedTab,
                addAction: {
                    isShowingCreateOptions = true
                }
            )
            .ignoresSafeArea(.container, edges: .bottom)
        }
        .overlay {
            if isAnalyzingImage {
                analysisOverlay
            }
        }
        .confirmationDialog(
            "Create Homework",
            isPresented: $isShowingCreateOptions,
            titleVisibility: .visible
        ) {
            Button("Add Note") {
                addSeed = .blank
            }

            Button("Camera") {
                startCameraFlow()
            }

            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Choose how to create your homework.")
        }
        .sheet(item: $addSeed) { seed in
            AddHomeworkView(seed: seed)
        }
        .fullScreenCover(isPresented: $isShowingCamera) {
            CameraPickerView(
                onImagePicked: { image in
                    isShowingCamera = false
                    analyzeImage(image)
                },
                onCancel: {
                    isShowingCamera = false
                }
            )
            .ignoresSafeArea()
        }
        .alert(item: $appAlert) { alert in
            if let primaryButtonTitle = alert.primaryButtonTitle, let primaryAction = alert.primaryAction {
                Alert(
                    title: Text(alert.title),
                    message: Text(alert.message),
                    primaryButton: .default(Text(primaryButtonTitle), action: primaryAction),
                    secondaryButton: .cancel(Text("Cancel"))
                )
            } else {
                Alert(
                    title: Text(alert.title),
                    message: Text(alert.message),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }

    private var analysisOverlay: some View {
        ZStack(alignment: .center) {
            Color.black.opacity(0.22)

            VStack(spacing: 14) {
                ProgressView()
                    .controlSize(.large)

                Text("Analyzing homework...")
                    .font(.headline)
            }
            .padding(24)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 18, x: 0, y: 10)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }

    private func startCameraFlow() {
        let trimmedAPIKey = settingsViewModel.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedAPIKey.isEmpty else {
            appAlert = AppAlert(
                title: "Gemini API Key Required",
                message: "Add your Gemini API key in Settings before using the camera.",
                primaryButtonTitle: "Open Settings",
                primaryAction: {
                    selectedTab = .settings
                }
            )
            return
        }

        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            appAlert = .simple(
                title: "Camera Unavailable",
                message: "This device does not have an available camera."
            )
            return
        }

        isShowingCamera = true
    }

    private func analyzeImage(_ image: UIImage) {
        let apiKey = settingsViewModel.apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !apiKey.isEmpty else {
            appAlert = .simple(
                title: "Gemini API Key Required",
                message: "Add your Gemini API key in Settings before using the camera."
            )
            return
        }

        isAnalyzingImage = true

        Task {
            do {
                let suggestedTitle = try await geminiService.suggestHomeworkTitle(from: image, apiKey: apiKey)
                isAnalyzingImage = false
                addSeed = .cameraTitle(suggestedTitle)
            } catch {
                isAnalyzingImage = false
                appAlert = .simple(
                    title: "Unable to Analyze Image",
                    message: error.localizedDescription
                )
            }
        }
    }
}
