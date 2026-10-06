import SwiftUI

struct FaceCustomiserView: View {
    @Binding var face: FaceCustomisation
    let bodyType: BodyType
    let skinTone: SkinTone

    @State private var tab = FaceCustomiserTab.face
    @Environment(\.spelling) private var spelling

    var body: some View {
        VStack(spacing: 12) {
            AvatarBust(
                appearance: AvatarAppearance(bodyType: bodyType, skinTone: skinTone, face: face),
                height: 170
            )
            tabBar
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(tab.controls) { control in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(control.title(for: spelling))
                                .font(.headline)
                            controlView(control)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 4)
            }
        }
    }

    private var tabBar: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                ForEach(FaceCustomiserTab.allCases) { item in
                    Button {
                        tab = item
                    } label: {
                        Text(item.title)
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .foregroundStyle(tab == item ? Color.white : Color.primary)
                            .background(tab == item ? AnyShapeStyle(.tint) : AnyShapeStyle(.quaternary), in: .capsule)
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(tab == item ? .isSelected : [])
                }
            }
        }
        .scrollIndicators(.hidden)
    }

    @ViewBuilder
    private func controlView(_ control: FaceControl) -> some View {
        switch control {
        case .faceShape: OptionChips(selection: $face.faceShape)
        case .hairStyle: OptionChips(selection: $face.hairStyle)
        case .hairColour: ColourSwatches(selection: $face.hairColour)
        case .eyeColour: ColourSwatches(selection: $face.eyeColour)
        case .eyebrowStyle: OptionChips(selection: $face.eyebrowStyle)
        case .eyebrowPosition: OptionChips(selection: $face.eyebrowPosition)
        case .eyebrowColour: ColourSwatches(selection: $face.eyebrowColour)
        case .noseStyle: OptionChips(selection: $face.noseStyle)
        case .earStyle: OptionChips(selection: $face.earStyle)
        }
    }
}

#Preview {
    @Previewable @State var face = FaceCustomisation()
    FaceCustomiserView(face: $face, bodyType: .fem, skinTone: SkinTone.all[4])
        .padding()
}
