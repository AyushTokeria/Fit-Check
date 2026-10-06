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
                        option(for: bodyType)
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

    private func option(for bodyType: BodyType) -> some View {
        Button {
            draft.bodyType = bodyType
            onChosen()
        } label: {
            Text(bodyType.displayName)
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity)
                .frame(height: 260)
                .background(.quaternary, in: .rect(cornerRadius: 20))
                .overlay {
                    if draft.bodyType == bodyType {
                        RoundedRectangle(cornerRadius: 20).stroke(.tint, lineWidth: 2)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(draft.bodyType == bodyType ? .isSelected : [])
    }
}

#Preview {
    AvatarChoiceStepView(draft: OnboardingDraft(), onChosen: {})
        .padding()
}
