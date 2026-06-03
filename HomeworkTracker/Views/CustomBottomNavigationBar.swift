import SwiftUI

struct CustomBottomNavigationBar: View {
    @Binding var selectedTab: MainTab
    let addAction: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .fill(.bar)
                .shadow(color: .black.opacity(0.12), radius: 18, x: 0, y: -6)
                .frame(height: 76)
                .frame(maxHeight: .infinity, alignment: .bottom)

            HStack {
                tabButton(
                    tab: .homework,
                    iconName: selectedTab == .homework ? "books.vertical.fill" : "books.vertical",
                    label: "Homework List"
                )

                Spacer(minLength: 104)

                tabButton(
                    tab: .settings,
                    iconName: selectedTab == .settings ? "gearshape.fill" : "gearshape",
                    label: "Settings"
                )
            }
            .padding(.horizontal, 42)
            .frame(height: 74)

            Button(action: addAction) {
                Image(systemName: "plus")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 84, height: 84)
                    .background(Circle().fill(Color.blue))
                    .shadow(color: .blue.opacity(0.38), radius: 20, x: 0, y: 12)
                    .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 4)
            }
            .accessibilityLabel("Create Homework")
            .offset(y: -12)
        }
        .ignoresSafeArea()
    }

    private func tabButton(tab: MainTab, iconName: String, label: String) -> some View {
        Button {
            selectedTab = tab
        } label: {
            Image(systemName: iconName)
                .font(.system(size: 26, weight: .semibold))
                .foregroundStyle(selectedTab == tab ? .blue : .secondary)
                .frame(width: 56, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }
}
