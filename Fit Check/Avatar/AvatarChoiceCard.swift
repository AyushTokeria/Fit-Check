import SwiftUI

struct AvatarChoiceCard: View {
    let bodyType: BodyType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                AvatarView(appearance: AvatarAppearance(bodyType: bodyType), style: .neutral)
                    .frame(height: 280)
                Text(bodyType.displayName)
                    .font(.title3.weight(.semibold))
            }
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(.quaternary, in: .rect(cornerRadius: 20))
            .overlay {
                if isSelected {
                    RoundedRectangle(cornerRadius: 20).stroke(.tint, lineWidth: 2)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        AvatarChoiceCard(bodyType: .masc, isSelected: true, action: {})
        AvatarChoiceCard(bodyType: .fem, isSelected: false, action: {})
    }
    .padding()
}
