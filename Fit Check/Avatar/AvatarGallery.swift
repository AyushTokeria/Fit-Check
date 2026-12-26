import SwiftUI

#Preview("Bodies and skin tones") {
    ScrollView {
        VStack(spacing: 24) {
            HStack(spacing: 16) {
                AvatarView(appearance: AvatarAppearance(bodyType: .masc, skinTone: SkinTone.all[1]))
                AvatarView(appearance: AvatarAppearance(bodyType: .fem, skinTone: SkinTone.all[4]))
                AvatarView(appearance: AvatarAppearance(bodyType: .masc, skinTone: SkinTone.all[8]))
            }
            .frame(height: 260)
            HStack(spacing: 16) {
                AvatarView(appearance: AvatarAppearance(bodyType: .masc), style: .neutral)
                AvatarView(appearance: AvatarAppearance(bodyType: .fem), style: .neutral)
            }
            .frame(height: 260)
        }
        .padding()
    }
}

#Preview("Walking") {
    HStack(spacing: 8) {
        ForEach([0.0, 0.125, 0.25, 0.5, 0.75], id: \.self) { phase in
            AvatarView(appearance: AvatarAppearance(bodyType: .fem), pose: .walking(phase: phase))
        }
    }
    .frame(height: 260)
    .padding()
}
