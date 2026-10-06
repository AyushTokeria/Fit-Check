nonisolated struct AvatarAppearance: Equatable {
    var bodyType: BodyType
    var skinTone: SkinTone
    var face: FaceCustomisation

    init(bodyType: BodyType, skinTone: SkinTone = .default, face: FaceCustomisation = FaceCustomisation()) {
        self.bodyType = bodyType
        self.skinTone = skinTone
        self.face = face
    }
}

extension BodyProfile {
    var avatarAppearance: AvatarAppearance {
        AvatarAppearance(
            bodyType: bodyType,
            skinTone: skinTone,
            face: faceCustomisation ?? FaceCustomisation()
        )
    }
}
