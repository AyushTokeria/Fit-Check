nonisolated protocol FaceOption: RawRepresentable, CaseIterable, Identifiable, Codable, Hashable where RawValue == String {
    static var fallback: Self { get }
    var displayName: String { get }
    func displayName(for spelling: Spelling) -> String
}

extension FaceOption {
    var id: String { rawValue }

    func displayName(for spelling: Spelling) -> String {
        displayName
    }
}

nonisolated protocol ColourFaceOption: FaceOption {
    var hex: UInt32 { get }
}

extension HairColour: ColourFaceOption {}
extension EyeColour: ColourFaceOption {}

nonisolated enum FaceShape: String, FaceOption {
    case oval, round, square, heart, long

    static var fallback: FaceShape { .oval }

    var displayName: String {
        switch self {
        case .oval: "Oval"
        case .round: "Round"
        case .square: "Square"
        case .heart: "Heart"
        case .long: "Long"
        }
    }
}

nonisolated enum HairStyle: String, FaceOption {
    case bald, buzzed, short, medium, long, curly, afro, bun

    static var fallback: HairStyle { .short }

    var displayName: String {
        switch self {
        case .bald: "Bald"
        case .buzzed: "Buzzed"
        case .short: "Short"
        case .medium: "Medium"
        case .long: "Long"
        case .curly: "Curly"
        case .afro: "Afro"
        case .bun: "Bun"
        }
    }
}

nonisolated enum HairColour: String, FaceOption {
    case black, darkBrown, brown, auburn, ginger, blonde, platinum, grey, white, blue, pink

    static var fallback: HairColour { .brown }

    var displayName: String {
        switch self {
        case .black: "Black"
        case .darkBrown: "Dark brown"
        case .brown: "Brown"
        case .auburn: "Auburn"
        case .ginger: "Ginger"
        case .blonde: "Blonde"
        case .platinum: "Platinum"
        case .grey: "Grey"
        case .white: "White"
        case .blue: "Blue"
        case .pink: "Pink"
        }
    }

    func displayName(for spelling: Spelling) -> String {
        self == .grey ? spelling.grey : displayName
    }

    var hex: UInt32 {
        switch self {
        case .black: 0x1C1A1A
        case .darkBrown: 0x3B2A20
        case .brown: 0x5A3B27
        case .auburn: 0x7A3E25
        case .ginger: 0xB5532B
        case .blonde: 0xD9B26B
        case .platinum: 0xE9DCC0
        case .grey: 0x9A9A9A
        case .white: 0xE8E8E8
        case .blue: 0x3A6EA5
        case .pink: 0xD96FA0
        }
    }
}

nonisolated enum EyeColour: String, FaceOption {
    case darkBrown, brown, hazel, amber, green, blue, grey

    static var fallback: EyeColour { .brown }

    var displayName: String {
        switch self {
        case .darkBrown: "Dark brown"
        case .brown: "Brown"
        case .hazel: "Hazel"
        case .amber: "Amber"
        case .green: "Green"
        case .blue: "Blue"
        case .grey: "Grey"
        }
    }

    func displayName(for spelling: Spelling) -> String {
        self == .grey ? spelling.grey : displayName
    }

    var hex: UInt32 {
        switch self {
        case .darkBrown: 0x3B2418
        case .brown: 0x5A3A22
        case .hazel: 0x8B6B3E
        case .amber: 0xB07A2A
        case .green: 0x5E8B5A
        case .blue: 0x4A7DB5
        case .grey: 0x8A97A3
        }
    }
}

nonisolated enum EyebrowStyle: String, FaceOption {
    case straight, arched, thick, thin

    static var fallback: EyebrowStyle { .straight }

    var displayName: String {
        switch self {
        case .straight: "Straight"
        case .arched: "Arched"
        case .thick: "Thick"
        case .thin: "Thin"
        }
    }
}

nonisolated enum EyebrowPosition: String, FaceOption {
    case low, mid, high

    static var fallback: EyebrowPosition { .mid }

    var displayName: String {
        switch self {
        case .low: "Low"
        case .mid: "Middle"
        case .high: "High"
        }
    }
}

nonisolated enum NoseStyle: String, FaceOption {
    case small, medium, wide, pointed

    static var fallback: NoseStyle { .medium }

    var displayName: String {
        switch self {
        case .small: "Small"
        case .medium: "Medium"
        case .wide: "Wide"
        case .pointed: "Pointed"
        }
    }
}

nonisolated enum EarStyle: String, FaceOption {
    case small, medium, large

    static var fallback: EarStyle { .medium }

    var displayName: String {
        switch self {
        case .small: "Small"
        case .medium: "Medium"
        case .large: "Large"
        }
    }
}

nonisolated enum FaceSource: String, Codable, CaseIterable {
    case selfie
    case custom

    var displayName: String {
        switch self {
        case .selfie: "Selfie"
        case .custom: "Designed face"
        }
    }
}
