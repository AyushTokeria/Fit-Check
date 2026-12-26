import SwiftUI

struct FaceCustomiserStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Design a face")
                .font(.largeTitle.bold())
            Text("Pick a look that feels like you. You can change it any time in Settings.")
                .foregroundStyle(.secondary)
            FaceCustomiserView(
                face: $draft.face,
                bodyType: draft.bodyType ?? .masc,
                skinTone: draft.skinTone
            )
        }
    }
}

#Preview {
    FaceCustomiserStepView(draft: OnboardingDraft())
        .padding()
}
