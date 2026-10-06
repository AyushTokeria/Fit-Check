import Foundation

nonisolated enum WheelAppearance {
    static func displayOrder(_ values: [Int]) -> [Int] {
        values.sorted(by: >)
    }

    static func opacity(distance: Double, expanded: Bool) -> Double {
        let distance = abs(distance)
        let stops: [(distance: Double, opacity: Double)] = expanded
            ? [(0, 1), (1, 0.7), (2, 0.4), (2.6, 0)]
            : [(0, 1), (1, 0.25), (1.6, 0)]
        guard let last = stops.last, distance < last.distance else { return 0 }
        for (lower, upper) in zip(stops, stops.dropFirst()) where distance <= upper.distance {
            let progress = (distance - lower.distance) / (upper.distance - lower.distance)
            return lower.opacity + (upper.opacity - lower.opacity) * progress
        }
        return 0
    }

    static func scale(distance: Double) -> Double {
        max(0.8, 1 - 0.2 * abs(distance))
    }
}
