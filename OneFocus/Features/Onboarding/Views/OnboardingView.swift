import SwiftUI

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentStep: Int = 0
    
    private let totalSteps = 5
    
    var body: some View {
        ZStack {
            Color.background
                .ignoresSafeArea()
            
            TabView(selection: $currentStep) {
                // Step 1: Welcome
                OnboardingStepView(
                    step: 0,
                    totalSteps: totalSteps,
                    icon: "sparkles",
                    title: "OneFocus",
                    subtitle: "A calm space for daily reflection.",
                    description: "Every day, set one focus and reflect on your progress. Simple, intentional, focused.",
                    showEarlyAccess: true,
                    currentStep: $currentStep,
                    hasSeenOnboarding: $hasSeenOnboarding
                )
                .tag(0)
                
                // Step 2: One Focus
                OnboardingStepView(
                    step: 1,
                    totalSteps: totalSteps,
                    icon: "target",
                    title: "One Focus, Each Day",
                    subtitle: "What matters most today?",
                    description: "Start your day by writing your main focus. Keep it simple and achievable. You have 30 minutes to edit.",
                    showEarlyAccess: false,
                    currentStep: $currentStep,
                    hasSeenOnboarding: $hasSeenOnboarding
                )
                .tag(1)
                
                // Step 3: Evening Reflection
                OnboardingStepView(
                    step: 2,
                    totalSteps: totalSteps,
                    icon: "moon.stars",
                    title: "Evening Reflection",
                    subtitle: "How did it go?",
                    description: "Return at the end of your day to reflect. Track what worked, what didn't, and learn from each day.",
                    showEarlyAccess: false,
                    currentStep: $currentStep,
                    hasSeenOnboarding: $hasSeenOnboarding
                )
                .tag(2)
                
                // Step 4: Timeline
                OnboardingStepView(
                    step: 3,
                    totalSteps: totalSteps,
                    icon: "calendar",
                    title: "Your Timeline",
                    subtitle: "Review your journey",
                    description: "Swipe to explore your days, weeks, and months. Watch your patterns emerge over time.",
                    showEarlyAccess: false,
                    currentStep: $currentStep,
                    hasSeenOnboarding: $hasSeenOnboarding
                )
                .tag(3)
                
                // Step 5: Get Started
                OnboardingStepView(
                    step: 4,
                    totalSteps: totalSteps,
                    icon: "pencil",
                    title: "Ready to Begin",
                    subtitle: "Start your first day",
                    description: "Your journey starts with today's focus. Take a moment to think about what matters most right now.",
                    showEarlyAccess: false,
                    currentStep: $currentStep,
                    hasSeenOnboarding: $hasSeenOnboarding,
                    isLastStep: true
                )
                .tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut, value: currentStep)
            
            // Custom Page Indicator
            VStack {
                Spacer()
                
                HStack(spacing: 8) {
                    ForEach(0..<totalSteps, id: \.self) { index in
                        Circle()
                            .fill(index == currentStep ? Color.accentPurple : Color.cardSurface)
                            .frame(width: 8, height: 8)
                            .animation(.easeInOut(duration: 0.2), value: currentStep)
                    }
                }
                .padding(.bottom, 32)
            }
            .ignoresSafeArea()
        }
    }
}

struct OnboardingStepView: View {
    let step: Int
    let totalSteps: Int
    let icon: String
    let title: String
    let subtitle: String
    let description: String
    let showEarlyAccess: Bool
    @Binding var currentStep: Int
    @Binding var hasSeenOnboarding: Bool
    var isLastStep: Bool = false
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            Image(systemName: icon)
                .font(.system(size: 60, weight: .light))
                .foregroundColor(.accentPurple)
                .padding(.bottom, 8)
            
            VStack(spacing: 12) {
                Text(title)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.primaryText)
                    .multilineTextAlignment(.center)
                
                Text(subtitle)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.primaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                
                Text(description)
                    .font(.body)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.top, 4)
                
                if showEarlyAccess {
                    VStack(spacing: 6) {
                        Text("Early access")
                            .font(.footnote.weight(.semibold))
                            .foregroundColor(.secondaryText)
                            .textCase(.uppercase)
                            .tracking(0.8)
                        
                        Text("This app is free while we're shaping it together.\nPro features will be introduced later.")
                            .font(.footnote)
                            .foregroundColor(.secondaryText.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 12)
                }
            }
            
            Spacer()
            
            // Action Button
            VStack(spacing: 12) {
                if isLastStep {
                    Button(action: {
                        withAnimation {
                            hasSeenOnboarding = true
                        }
                    }) {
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
                } else {
                    Button(action: {
                        withAnimation {
                            currentStep += 1
                        }
                    }) {
                        Text("Continue")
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
                }
                
                if !isLastStep {
                    Button(action: {
                        withAnimation {
                            hasSeenOnboarding = true
                        }
                    }) {
                        Text("Skip")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.secondaryText)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Spacer().frame(height: 24)
        }
    }
}

#Preview("Onboarding") {
    OnboardingView(hasSeenOnboarding: .constant(false))
        .preferredColorScheme(.dark)
}
