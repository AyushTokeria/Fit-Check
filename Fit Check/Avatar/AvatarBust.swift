import SwiftUI

struct AvatarBust: View {
    let appearance: AvatarAppearance
    var facePhoto: Image?
    var height: CGFloat = 200

    var body: some View {
        AvatarView(appearance: appearance, facePhoto: facePhoto)
            .frame(height: height * 3)
            .frame(height: height, alignment: .top)
            .clipped()
    }
}

#Preview {
    AvatarBust(appearance: AvatarAppearance(bodyType: .fem, skinTone: SkinTone.all[3]))
}
