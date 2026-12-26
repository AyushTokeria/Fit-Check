nonisolated enum FaceControl: CaseIterable, Identifiable {
    case faceShape
    case hairStyle
    case hairColour
    case eyeColour
    case eyebrowStyle
    case eyebrowPosition
    case eyebrowColour
    case noseStyle
    case earStyle

    var id: Self { self }

    func title(for spelling: Spelling) -> String {
        switch self {
        case .faceShape: "Face shape"
        case .hairStyle: "Hair style"
        case .hairColour: "Hair \(spelling.colour)"
        case .eyeColour: "Eye \(spelling.colour)"
        case .eyebrowStyle: "Eyebrow style"
        case .eyebrowPosition: "Eyebrow position"
        case .eyebrowColour: "Eyebrow \(spelling.colour)"
        case .noseStyle: "Nose"
        case .earStyle: "Ears"
        }
    }
}

nonisolated enum FaceCustomiserTab: CaseIterable, Identifiable {
    case face
    case hair
    case eyes
    case brows
    case nose
    case ears

    var id: Self { self }

    var title: String {
        switch self {
        case .face: "Face"
        case .hair: "Hair"
        case .eyes: "Eyes"
        case .brows: "Brows"
        case .nose: "Nose"
        case .ears: "Ears"
        }
    }

    var controls: [FaceControl] {
        switch self {
        case .face: [.faceShape]
        case .hair: [.hairStyle, .hairColour]
        case .eyes: [.eyeColour]
        case .brows: [.eyebrowStyle, .eyebrowPosition, .eyebrowColour]
        case .nose: [.noseStyle]
        case .ears: [.earStyle]
        }
    }
}
