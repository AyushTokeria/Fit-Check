nonisolated enum Region: String, Codable, CaseIterable, Identifiable {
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

    var braSystem: BraSystem {
        switch self {
        case .uk: .uk
        case .us: .us
        }
    }
}

nonisolated enum BodyType: String, Codable, CaseIterable, Identifiable {
    case masc
    case fem

    var id: Self { self }

    var displayName: String {
        switch self {
        case .masc: "Man"
        case .fem: "Woman"
        }
    }
}

nonisolated enum FitPreference: String, Codable, CaseIterable, Identifiable {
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

nonisolated enum MeasurementUnits: String, Codable, CaseIterable, Identifiable {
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
