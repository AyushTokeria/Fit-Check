import SwiftUI

struct BaseAvatarEditSheet: View {
    let profile: BodyProfile
    @State private var bodyType: BodyType

    init(profile: BodyProfile) {
        self.profile = profile
        _bodyType = State(initialValue: profile.bodyType)
    }

    var body: some View {
        EditSheet(title: "Base avatar", detents: [.large]) {
            profile.updateBodyType(bodyType)
        } content: {
            HStack(spacing: 20) {
                ForEach(BodyType.allCases) { type in
                    AvatarChoiceCard(bodyType: type, isSelected: bodyType == type) {
                        bodyType = type
                    }
                }
            }
        }
    }
}

struct SkinToneEditSheet: View {
    let profile: BodyProfile
    @State private var tone: SkinTone
    @State private var photo: Image?
    @Environment(\.imageStore) private var imageStore

    init(profile: BodyProfile) {
        self.profile = profile
        _tone = State(initialValue: profile.skinTone)
    }

    var body: some View {
        EditSheet(title: "Skin tone", detents: [.large]) {
            profile.updateSkinTone(tone)
        } content: {
            VStack(spacing: 24) {
                AvatarView(
                    appearance: AvatarAppearance(
                        bodyType: profile.bodyType,
                        skinTone: tone,
                        face: profile.faceCustomisation ?? FaceCustomisation()
                    ),
                    facePhoto: photo
                )
                .frame(height: 240)
                SkinTonePicker(selection: $tone)
            }
        }
        .task { photo = profile.loadFacePhoto(from: imageStore) }
    }
}

struct FaceEditSheet: View {
    let profile: BodyProfile
    @State private var source: FaceSource
    @State private var face: FaceCustomisation
    @State private var newSelfie: Data?
    @State private var existingPhoto: Image?
    @Environment(\.imageStore) private var imageStore
    @Environment(\.dismiss) private var dismiss

    init(profile: BodyProfile) {
        self.profile = profile
        _source = State(initialValue: profile.faceSource ?? .custom)
        _face = State(initialValue: profile.faceCustomisation ?? FaceCustomisation())
    }

    private var plan: FaceEditPlan? {
        FaceEditPlan.make(source: source, hasNewPhoto: newSelfie != nil, existingPhotoID: profile.facePhotoID)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Picker("Face", selection: $source) {
                    ForEach(FaceSource.allCases, id: \.self) { source in
                        Text(source == .selfie ? "Own face" : "Design a face").tag(source)
                    }
                }
                .pickerStyle(.segmented)
                if source == .selfie {
                    Spacer()
                    SelfieCaptureView(selfieData: $newSelfie, existingImage: existingPhoto)
                    Spacer()
                } else {
                    FaceCustomiserView(face: $face, bodyType: profile.bodyType, skinTone: profile.skinTone)
                }
            }
            .padding()
            .navigationTitle("Face")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", action: save)
                        .disabled(plan == nil)
                }
            }
        }
        .presentationDetents([.large])
        .task { existingPhoto = profile.loadFacePhoto(from: imageStore) }
    }

    private func save() {
        guard let plan else { return }
        let oldPhotoID = profile.facePhotoID
        switch plan.source {
        case .selfie:
            if plan.savesNewPhoto {
                guard let data = newSelfie, let id = try? imageStore.save(data) else { return }
                profile.updateSelfie(photoID: id)
                if plan.deletesExistingPhoto, let oldPhotoID {
                    try? imageStore.delete(oldPhotoID)
                }
            } else {
                profile.useSelfie()
            }
        case .custom:
            profile.updateFaceCustomisation(face)
            if plan.deletesExistingPhoto, let oldPhotoID {
                try? imageStore.delete(oldPhotoID)
            }
        }
        dismiss()
    }
}

#Preview("Base avatar") {
    BaseAvatarEditSheet(profile: .sample())
}

#Preview("Skin tone") {
    SkinToneEditSheet(profile: .sample())
}

#Preview("Face") {
    FaceEditSheet(profile: .sample())
}
