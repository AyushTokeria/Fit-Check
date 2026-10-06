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
            WeightWheels(weightKg: $draft.weightKg, units: draft.units)
            Spacer()
        }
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
