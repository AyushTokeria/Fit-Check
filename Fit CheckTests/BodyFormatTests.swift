import Foundation
import Testing
@testable import Fit_Check

struct BodyFormatTests {

    private let locale = Locale(identifier: "en_US")

    @Test func heightInMetricIsWholeCentimetres() {
        #expect(BodyFormat.height(cm: 177.6, units: .metric) == "178 cm")
        #expect(BodyFormat.height(cm: 170, units: .metric) == "170 cm")
    }

    @Test func heightInImperialIsFeetAndInches() {
        #expect(BodyFormat.height(cm: 178, units: .imperial) == "5 ft 10 in")
        #expect(BodyFormat.height(cm: 170, units: .imperial) == "5 ft 7 in")
    }

    @Test func weightFollowsUnits() {
        #expect(BodyFormat.weight(kg: 70, units: .metric) == "70 kg")
        #expect(BodyFormat.weight(kg: 70, units: .imperial) == "154 lbs")
        #expect(BodyFormat.weight(kg: 70.4, units: .metric) == "70 kg")
    }

    @Test func lengthShowsAtMostOneDecimal() {
        #expect(BodyFormat.length(cm: 82, units: .metric, locale: locale) == "82 cm")
        #expect(BodyFormat.length(cm: 82.5, units: .metric, locale: locale) == "82.5 cm")
        #expect(BodyFormat.length(cm: 82.46, units: .metric, locale: locale) == "82.5 cm")
        #expect(BodyFormat.length(cm: 82, units: .imperial, locale: locale) == "32.3 in")
    }

    @Test func lengthUsesTheLocalesDecimalSeparator() {
        let german = Locale(identifier: "de_DE")
        #expect(BodyFormat.length(cm: 82.5, units: .metric, locale: german) == "82,5 cm")
    }

    @Test func braSizeDisplayTextIncludesTheSystem() {
        #expect(BraSize(band: 34, cup: "DD", system: .uk).displayText == "34DD (UK)")
        #expect(BraSize(band: 36, cup: "C", system: .us).displayText == "36C (US)")
    }

}
