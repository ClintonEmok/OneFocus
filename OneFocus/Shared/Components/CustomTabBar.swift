import SwiftUI

struct CustomTabBar: View {
    @Binding var selection: Int

    var body: some View {
        HStack(spacing: 32) {
            tabButton(systemIcon: "house.fill", index: 0)
            tabButton(systemIcon: "calendar", index: 1)
            tabButton(systemIcon: "gearshape", index: 2)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 18)
        .background(Color.cardSurface)
        .clipShape(Capsule())
        .shadow(color: Color.background.opacity(0.06), radius: 6, x: 0, y: 4)
    }

    @ViewBuilder
    private func tabButton(systemIcon: String, index: Int) -> some View {
        Button(action: { selection = index }) {
            Image(systemName: systemIcon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(selection == index ? .primaryText : .secondaryText)
                .padding(10)
                .background(selection == index ? Color.cardSurfaceElevated : Color.clear)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

struct CustomTabBar_Previews: PreviewProvider {
    struct Wrapper: View {
        @State var sel = 0
        var body: some View { CustomTabBar(selection: $sel) }
    }
    static var previews: some View {
        Wrapper()
            .padding()
            .previewLayout(.sizeThatFits)
    }
}
