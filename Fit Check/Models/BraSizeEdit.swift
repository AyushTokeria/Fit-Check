nonisolated struct BraSizeEdit: Equatable {
    var band: Int
    var cupIndex: Int
    private(set) var system: BraSystem

    init(from size: BraSize?, defaultSystem: BraSystem) {
        if let size, size.isValid {
            band = size.band
            system = size.system
            cupIndex = BraSize.cups(in: size.system).firstIndex(of: size.cup) ?? 0
        } else {
            band = 34
            system = defaultSystem
            cupIndex = BraSize.cups(in: defaultSystem).firstIndex(of: "B") ?? 0
        }
    }

    var cups: [String] {
        BraSize.cups(in: system)
    }

    var cup: String {
        cups[min(max(cupIndex, 0), cups.count - 1)]
    }

    var size: BraSize {
        BraSize(band: band, cup: cup, system: system)
    }

    mutating func setSystem(_ newSystem: BraSystem) {
        guard newSystem != system else { return }
        let newCups = BraSize.cups(in: newSystem)
        if let converted = size.converted(to: newSystem), let index = newCups.firstIndex(of: converted.cup) {
            cupIndex = index
        } else {
            cupIndex = min(cupIndex, newCups.count - 1)
        }
        system = newSystem
    }
}
