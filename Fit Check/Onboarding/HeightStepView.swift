import SwiftUI

struct HeightStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Height")
                .font(.largeTitle.bold())
            Text("Scroll to set your height. An estimate is fine.")
                .foregroundStyle(.secondary)
            Spacer()
            HStack(spacing: 8) {
                wheels
            }
            .frame(maxWidth: .infinity)
            Spacer()
        }
    }

    @ViewBuilder
    private var wheels: some View {
        switch draft.units {
        case .metric:
            WheelPicker(
                values: Array(HeightWheel.centimetres),
                selection: $draft.heightWholeCm,
                accessibilityTitle: "Height in centimetres"
            )
            unitLabel("cm")
        case .imperial:
            WheelPicker(
                values: Array(HeightWheel.feet),
                selection: $draft.heightFeet,
                accessibilityTitle: "Feet"
            )
            unitLabel("ft")
            WheelPicker(
                values: Array(HeightWheel.inches(forFeet: draft.heightFeet)),
                selection: $draft.heightInches,
                accessibilityTitle: "Inches"
            )
            .id(draft.heightFeet)
            unitLabel("in")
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
    return HeightStepView(draft: draft)
        .padding()
}

#Preview("Imperial") {
    let draft = OnboardingDraft()
    draft.region = .us
    return HeightStepView(draft: draft)
        .padding()
}
