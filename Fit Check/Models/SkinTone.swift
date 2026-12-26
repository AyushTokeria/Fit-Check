nonisolated struct SkinTone: Identifiable, Equatable, Hashable {
    let id: String
    let name: String
    let hex: UInt32

    static let all: [SkinTone] = [
        SkinTone(id: "tone1", name: "Porcelain", hex: 0xF8E0D0),
        SkinTone(id: "tone2", name: "Fair", hex: 0xF1CDB3),
        SkinTone(id: "tone3", name: "Light", hex: 0xE8B895),
        SkinTone(id: "tone4", name: "Light medium", hex: 0xDDA27C),
        SkinTone(id: "tone5", name: "Medium", hex: 0xC98A63),
        SkinTone(id: "tone6", name: "Olive", hex: 0xB57A55),
        SkinTone(id: "tone7", name: "Tan", hex: 0xA06645),
        SkinTone(id: "tone8", name: "Brown", hex: 0x85503A),
        SkinTone(id: "tone9", name: "Deep brown", hex: 0x6A3D2C),
        SkinTone(id: "tone10", name: "Deep", hex: 0x4A2B1F),
    ]

    static let `default` = all[3]

    static func tone(id: String?) -> SkinTone? {
        all.first { $0.id == id }
    }
}
