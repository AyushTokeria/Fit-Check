import Testing
@testable import Fit_Check

struct WheelAppearanceTests {

    private let samples = stride(from: 0.0, through: 4.0, by: 0.05).map { $0 }

    @Test func selectedNumberIsFullyVisibleInBothStates() {
        #expect(WheelAppearance.opacity(distance: 0, expanded: false) == 1)
        #expect(WheelAppearance.opacity(distance: 0, expanded: true) == 1)
    }

    @Test func atRestOnlyTheNeighboursAreFaint() {
        let neighbour = WheelAppearance.opacity(distance: 1, expanded: false)
        #expect(neighbour > 0 && neighbour < 0.5)
        #expect(WheelAppearance.opacity(distance: 2, expanded: false) == 0)
        #expect(WheelAppearance.opacity(distance: 3, expanded: false) == 0)
    }

    @Test func whileTouchedTwoNumbersEitherSideAreVisible() {
        let first = WheelAppearance.opacity(distance: 1, expanded: true)
        let second = WheelAppearance.opacity(distance: 2, expanded: true)
        #expect(first > 0.5 && first < 1)
        #expect(second > 0 && second < first)
        #expect(WheelAppearance.opacity(distance: 3, expanded: true) == 0)
    }

    @Test func touchingMakesNeighboursBrighterAtEveryDistance() {
        for distance in samples {
            #expect(
                WheelAppearance.opacity(distance: distance, expanded: true)
                    >= WheelAppearance.opacity(distance: distance, expanded: false)
            )
        }
    }

    @Test func opacityNeverIncreasesWithDistance() {
        for expanded in [false, true] {
            var previous = 1.0
            for distance in samples {
                let value = WheelAppearance.opacity(distance: distance, expanded: expanded)
                #expect(value <= previous)
                #expect(value >= 0 && value <= 1)
                previous = value
            }
        }
    }

    @Test func opacityIsSymmetricAboveAndBelow() {
        #expect(
            WheelAppearance.opacity(distance: -1.3, expanded: true)
                == WheelAppearance.opacity(distance: 1.3, expanded: true)
        )
    }

    @Test func selectedNumberIsLargestAndShrinkingStops() {
        #expect(WheelAppearance.scale(distance: 0) == 1)
        #expect(WheelAppearance.scale(distance: 0.5) < 1)
        #expect(WheelAppearance.scale(distance: 1) == 0.8)
        #expect(WheelAppearance.scale(distance: 3) == 0.8)
    }

    @Test func higherNumbersAreDisplayedAboveLowerOnes() {
        #expect(WheelAppearance.displayOrder([1, 2, 3, 4]) == [4, 3, 2, 1])
        #expect(WheelAppearance.displayOrder([]) == [])
        #expect(WheelAppearance.displayOrder([7]) == [7])
    }

    @Test func displayOrderIsTheSameWhateverTheInputOrder() {
        #expect(WheelAppearance.displayOrder([3, 1, 2]) == [3, 2, 1])
    }

}
