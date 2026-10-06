import SwiftUI

struct ProfileAvatarView: View {
    let profile: BodyProfile
    var pose = AvatarPose.standing

    @Environment(\.imageStore) private var imageStore
    @State private var photo: Image?

    var body: some View {
        AvatarView(appearance: profile.avatarAppearance, pose: pose, facePhoto: photo)
            .task(id: profile.facePhotoID) {
                photo = loadPhoto()
            }
    }

    private func loadPhoto() -> Image? {
        guard profile.faceSource == .selfie,
              let id = profile.facePhotoID,
              let data = imageStore.load(id)
        else { return nil }
        return Image(imageData: data)
    }
}

#Preview(traits: .sampleProfile) {
    ProfileAvatarView(profile: .sample())
        .frame(height: 400)
}
