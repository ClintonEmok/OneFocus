import SwiftUI

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool

    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                VStack(spacing: 10) {
                    Text("OneFocus")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.primaryText)

                    Text("A calm space for daily reflection.")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.primaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)

                    VStack(spacing: 6) {
                        Text("Early access")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(.secondaryText)
                            .textCase(.uppercase)
                            .tracking(0.8)

                        Text("This app is free while we’re shaping it together.\nPro features will be introduced later.")
                            .font(.footnote)
                            .foregroundColor(.secondaryText.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                }

                Spacer()

                Button(action: { hasSeenOnboarding = true }) {
                    Text("Start writing")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.background)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.accentPurple)
                        )
                        .padding(.horizontal, 28)
                }
                .buttonStyle(.plain)

                Spacer().frame(height: 24)
            }
        }
    }
}

#Preview("Onboarding") {
    OnboardingView(hasSeenOnboarding: .constant(false))
        .preferredColorScheme(.dark)
}
