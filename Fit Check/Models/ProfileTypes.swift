enum Region: String, Codable, CaseIterable, Identifiable {
    case uk
    case us

    var id: Self { self }

    var defaultUnits: MeasurementUnits {
        switch self {
        case .uk: .metric
        case .us: .imperial
        }
    }
}

enum BodyType: String, Codable, CaseIterable, Identifiable {
    case masc
    case fem

    var id: Self { self }
}

enum FitPreference: String, Codable, CaseIterable, Identifiable {
    case slim
    case regular
    case relaxed

    var id: Self { self }
}

enum MeasurementUnits: String, Codable, CaseIterable, Identifiable {
    case metric
    case imperial

    var id: Self { self }
}
