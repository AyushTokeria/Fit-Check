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
                    if step.isSkippable {
                        Button("Skip", action: skip)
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
        case .units:
            UnitsStepView(draft: draft)
        case .bodyType:
            BodyTypeStepView(draft: draft)
        case .height:
            HeightStepView(draft: draft)
        case .weight:
            WeightStepView(draft: draft)
        case .measurements:
            MeasurementsStepView(draft: draft)
        case .fitPreference:
            FitPreferenceStepView(draft: draft)
        case .welcome, .facePhoto, .avatarPreview:
            Text(step.title)
                .font(.largeTitle.bold())
        }
    }

    private func advance() {
        if let next = step.next {
            step = next
        } else {
            finish()
        }
    }

    private func skip() {
        if step.skipFinishesOnboarding {
            finish(skippingMeasurements: true)
        } else if let next = step.next {
            step = next
        }
    }

    private func finish(skippingMeasurements: Bool = false) {
        if let profile = draft.makeProfile(skippingMeasurements: skippingMeasurements) {
            modelContext.insert(profile)
        }
    }
}

#Preview(traits: .sampleData) {
    OnboardingView()
}
