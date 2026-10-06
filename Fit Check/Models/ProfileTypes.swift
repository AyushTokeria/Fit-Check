enum Region: String, Codable, CaseIterable, Identifiable {
    case uk
    case us

    var id: Self { self }

    var displayName: String {
        switch self {
        case .uk: "United Kingdom"
        case .us: "United States"
        }
    }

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

    var displayName: String {
        switch self {
        case .masc: "Masculine"
        case .fem: "Feminine"
        }
    }
}

enum FitPreference: String, Codable, CaseIterable, Identifiable {
    case slim
    case regular
    case relaxed

    var id: Self { self }

    var displayName: String {
        switch self {
        case .slim: "Slim"
        case .regular: "Regular"
        case .relaxed: "Relaxed"
        }
    }
}

enum MeasurementUnits: String, Codable, CaseIterable, Identifiable {
    case metric
    case imperial

    var id: Self { self }

    var displayName: String {
        switch self {
        case .metric: "Metric (cm, kg)"
        case .imperial: "Imperial (feet and inches, lbs)"
        }
    }

    var symbol: String {
        switch self {
        case .metric: "cm"
        case .imperial: "in"
        }
    }
}
