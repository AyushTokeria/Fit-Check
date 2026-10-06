nonisolated enum BraSystem: String, Codable, CaseIterable, Identifiable {
    case uk
    case us

    var id: Self { self }
}

nonisolated struct BraSize: Codable, Equatable, Hashable {
    var band: Int
    var cup: String
    var system: BraSystem

    static let validBands = 28...48

    private static let cupTable: [(uk: String, us: String)] = [
        ("AA", "AA"),
        ("A", "A"),
        ("B", "B"),
        ("C", "C"),
        ("D", "D"),
        ("DD", "DD"),
        ("E", "DDD"),
        ("F", "G"),
        ("FF", "H"),
        ("G", "I"),
        ("GG", "J"),
        ("H", "K"),
    ]

    static func cups(in system: BraSystem) -> [String] {
        switch system {
        case .uk: cupTable.map(\.uk)
        case .us: cupTable.map(\.us)
        }
    }

    var label: String {
        "\(band)\(cup)"
    }

    var displayText: String {
        "\(label) (\(system.rawValue.uppercased()))"
    }

    var isValid: Bool {
        Self.validBands.contains(band) && Self.cups(in: system).contains(cup)
    }

    func converted(to target: BraSystem) -> BraSize? {
        guard isValid else { return nil }
        if target == system { return self }
        guard let row = Self.cupTable.first(where: { cupName(in: system, of: $0) == cup }) else {
            return nil
        }
        return BraSize(band: band, cup: cupName(in: target, of: row), system: target)
    }

    private func cupName(in system: BraSystem, of row: (uk: String, us: String)) -> String {
        switch system {
        case .uk: row.uk
        case .us: row.us
        }
    }
}
