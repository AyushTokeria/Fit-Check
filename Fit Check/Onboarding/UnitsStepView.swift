import SwiftUI

struct UnitsStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Units")
                .font(.largeTitle.bold())
            Text("Choose how you'd like to enter your height, weight and measurements. You can change it later.")
                .foregroundStyle(.secondary)
            OptionList(options: MeasurementUnits.allCases, title: \.displayName, selection: selection)
            Spacer()
        }
    }

    private var selection: Binding<MeasurementUnits?> {
        Binding(
            get: { draft.units },
            set: { if let units = $0 { draft.setUnits(units) } }
        )
    }
}

#Preview {
    let draft = OnboardingDraft()
    draft.region = .uk
    return UnitsStepView(draft: draft)
        .padding()
}
