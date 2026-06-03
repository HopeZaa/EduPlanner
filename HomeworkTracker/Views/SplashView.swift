import SwiftUI

struct SplashView: View {
    @State private var isVisible = false

    var body: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Image("EduPlanner")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 360, height: 360)
            }
            .opacity(isVisible ? 1 : 0)
            .scaleEffect(isVisible ? 1 : 0.92)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.85)) {
                isVisible = true
            }
        }
    }
}
