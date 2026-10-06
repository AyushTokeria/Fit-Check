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
            HeightWheels(heightCm: $draft.heightCm, units: draft.units)
            Spacer()
        }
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
