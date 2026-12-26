import Foundation

nonisolated struct Spelling: Equatable {
    enum Variant {
        case uk
        case us
    }

    let variant: Variant

    init(variant: Variant) {
        self.variant = variant
    }

    init(region: Region?, locale: Locale = .current) {
        switch region {
        case .uk: variant = .uk
        case .us: variant = .us
        case nil: variant = locale.region?.identifier == "GB" ? .uk : .us
        }
    }

    var colour: String { variant == .uk ? "colour" : "color" }
    var grey: String { variant == .uk ? "Grey" : "Gray" }
    var personalization: String { variant == .uk ? "personalisation" : "personalization" }
    var personalized: String { variant == .uk ? "personalised" : "personalized" }
}
