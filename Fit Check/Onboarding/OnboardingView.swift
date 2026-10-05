import SwiftData
import SwiftUI

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var step = OnboardingStep.welcome
    @State private var draft = OnboardingDraft()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                ProgressView(
                    value: Double(step.rawValue + 1),
                    total: Double(OnboardingStep.allCases.count)
                )
                content
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                HStack {
                    if let previous = step.previous {
                        Button("Back") { step = previous }
                            .buttonStyle(.bordered)
                    }
                    if step.isSkippable, let next = step.next {
                        Button("Skip") { step = next }
                            .buttonStyle(.bordered)
                    }
                    Spacer()
                    Button(step.isLast ? "Finish" : "Next", action: advance)
                        .buttonStyle(.borderedProminent)
                        .disabled(!draft.canAdvance(from: step))
                }
            }
            .padding()
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .region:
            RegionStepView(draft: draft)
        case .bodyType:
            BodyTypeStepView(draft: draft)
        case .welcome, .measurements, .facePhoto, .avatarPreview:
            Text(step.title)
                .font(.largeTitle.bold())
        }
    }

    private func advance() {
        if let next = step.next {
            step = next
        } else {
            // Placeholder: measurements aren't collected yet, so they come from the sample profile.
            modelContext.insert(
                BodyProfile.sample(bodyType: draft.bodyType ?? .masc, region: draft.region ?? .uk)
            )
        }
    }
}

#Preview(traits: .sampleData) {
    OnboardingView()
}
