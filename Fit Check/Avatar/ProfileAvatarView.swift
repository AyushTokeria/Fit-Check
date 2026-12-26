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
        profile.loadFacePhoto(from: imageStore)
    }
}

extension BodyProfile {
    func loadFacePhoto(from store: any ImageStoring) -> Image? {
        guard faceSource == .selfie,
              let id = facePhotoID,
              let data = store.load(id)
        else { return nil }
        return Image(imageData: data)
    }
}

#Preview(traits: .sampleProfile) {
    ProfileAvatarView(profile: .sample())
        .frame(height: 400)
}
