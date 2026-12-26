import SwiftUI

struct RegionStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Where are you?")
                .font(.largeTitle.bold())
            Text("We use this to show sizes and measurements the way you're used to. You can change it later.")
                .foregroundStyle(.secondary)
            OptionList(options: Region.allCases, title: \.displayName, selection: $draft.region)
            Spacer()
        }
    }
}

#Preview {
    RegionStepView(draft: OnboardingDraft())
        .padding()
}
