import SwiftUI

struct SkinToneStepView: View {
    @Bindable var draft: OnboardingDraft

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Skin tone")
                .font(.largeTitle.bold())
            Text("Pick the tone closest to yours. It's used for your whole avatar, and you can change it any time in Settings.")
                .foregroundStyle(.secondary)
            AvatarView(appearance: draft.appearance, facePhoto: draft.selfieImage)
                .frame(height: 240)
                .frame(maxWidth: .infinity)
            SkinTonePicker(selection: $draft.skinTone)
            Spacer()
        }
    }
}

#Preview {
    SkinToneStepView(draft: OnboardingDraft())
        .padding()
}
