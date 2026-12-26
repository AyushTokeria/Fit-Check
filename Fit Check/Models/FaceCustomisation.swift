nonisolated struct FaceCustomisation: Codable, Equatable, Hashable {
    var faceShape = FaceShape.fallback
    var hairStyle = HairStyle.fallback
    var hairColour = HairColour.fallback
    var eyeColour = EyeColour.fallback
    var eyebrowStyle = EyebrowStyle.fallback
    var eyebrowPosition = EyebrowPosition.fallback
    var eyebrowColour = HairColour.fallback
    var noseStyle = NoseStyle.fallback
    var earStyle = EarStyle.fallback

    init() {}

    private enum CodingKeys: String, CodingKey {
        case faceShape, hairStyle, hairColour, eyeColour
        case eyebrowStyle, eyebrowPosition, eyebrowColour, noseStyle, earStyle
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        faceShape = Self.option(container, .faceShape)
        hairStyle = Self.option(container, .hairStyle)
        hairColour = Self.option(container, .hairColour)
        eyeColour = Self.option(container, .eyeColour)
        eyebrowStyle = Self.option(container, .eyebrowStyle)
        eyebrowPosition = Self.option(container, .eyebrowPosition)
        eyebrowColour = Self.option(container, .eyebrowColour)
        noseStyle = Self.option(container, .noseStyle)
        earStyle = Self.option(container, .earStyle)
    }

    private static func option<T: FaceOption>(
        _ container: KeyedDecodingContainer<CodingKeys>,
        _ key: CodingKeys
    ) -> T {
        (try? container.decodeIfPresent(T.self, forKey: key)) ?? T.fallback
    }
}
