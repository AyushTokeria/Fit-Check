import SwiftUI

struct AvatarChoiceStepView: View {
    @Bindable var draft: OnboardingDraft
    let onChosen: () -> Void

    @State private var showOptions = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 32) {
            Text("Let's first select your avatar")
                .font(.title.bold())
                .multilineTextAlignment(.center)
                .fadeIn()
            if showOptions {
                HStack(spacing: 20) {
                    ForEach(BodyType.allCases) { bodyType in
                        AvatarChoiceCard(bodyType: bodyType, isSelected: draft.bodyType == bodyType) {
                            draft.bodyType = bodyType
                            onChosen()
                        }
                    }
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.8), value: showOptions)
        .task {
            if !reduceMotion {
                try? await Task.sleep(for: .seconds(1.6))
            }
            showOptions = true
        }
    }
}

#Preview {
    AvatarChoiceStepView(draft: OnboardingDraft(), onChosen: {})
        .padding()
}
