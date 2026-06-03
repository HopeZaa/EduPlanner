import SwiftUI

struct RootView: View {
    @State private var isShowingSplash = true

    var body: some View {
        ZStack {
            if isShowingSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                MainShellView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: isShowingSplash)
        .task {
            try? await Task.sleep(for: .milliseconds(1700))
            isShowingSplash = false
        }
    }
}
