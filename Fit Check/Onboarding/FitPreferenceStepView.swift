import SwiftUI

struct FitPreferenceStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Fit preference")
                .font(.largeTitle.bold())
            Text("How do you like your clothes to fit? Slim sits closer to the body, relaxed leaves more room. You can change it later.")
                .foregroundStyle(.secondary)
            OptionList(options: FitPreference.allCases, title: \.displayName, selection: selection)
            Spacer()
        }
    }

    private var selection: Binding<FitPreference?> {
        Binding(
            get: { draft.fitPreference },
            set: { if let fit = $0 { draft.fitPreference = fit } }
        )
    }
}

#Preview {
    FitPreferenceStepView(draft: OnboardingDraft())
        .padding()
}
