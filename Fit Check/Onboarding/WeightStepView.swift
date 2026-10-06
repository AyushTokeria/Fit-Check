import SwiftUI

struct WeightStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weight")
                .font(.largeTitle.bold())
            Text("Scroll to set your weight. An estimate is fine.")
                .foregroundStyle(.secondary)
            Spacer()
            HStack(spacing: 8) {
                wheel
            }
            .frame(maxWidth: .infinity)
            Spacer()
        }
    }

    @ViewBuilder
    private var wheel: some View {
        switch draft.units {
        case .metric:
            WheelPicker(
                values: Array(WeightWheel.kilograms),
                selection: $draft.weightWholeKg,
                accessibilityTitle: "Weight in kilograms"
            )
            unitLabel("kg")
        case .imperial:
            WheelPicker(
                values: Array(WeightWheel.pounds),
                selection: $draft.weightWholePounds,
                accessibilityTitle: "Weight in pounds"
            )
            unitLabel("lbs")
        }
    }

    private func unitLabel(_ text: String) -> some View {
        Text(text)
            .font(.title3)
            .foregroundStyle(.secondary)
    }
}

#Preview("Metric") {
    let draft = OnboardingDraft()
    draft.region = .uk
    return WeightStepView(draft: draft)
        .padding()
}

#Preview("Imperial") {
    let draft = OnboardingDraft()
    draft.region = .us
    return WeightStepView(draft: draft)
        .padding()
}
