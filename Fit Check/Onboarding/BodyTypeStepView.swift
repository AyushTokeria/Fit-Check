import SwiftUI

struct BodyTypeStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Body type")
                .font(.largeTitle.bold())
            Text("Pick the body shape that suits you best. It sets the base shape of your avatar, and you can change it later.")
                .foregroundStyle(.secondary)
            OptionList(options: BodyType.allCases, title: \.displayName, selection: $draft.bodyType)
            Spacer()
        }
    }
}

#Preview {
    BodyTypeStepView(draft: OnboardingDraft())
        .padding()
}
