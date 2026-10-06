import SwiftUI

struct WeightWheels: View {
    @Binding var weightKg: Double
    let units: MeasurementUnits

    var body: some View {
        HStack(spacing: 8) {
            switch units {
            case .metric:
                WheelPicker(values: Array(WeightWheel.kilograms), selection: wholeKg, accessibilityTitle: "Weight in kilograms")
                unitLabel("kg")
            case .imperial:
                WheelPicker(values: Array(WeightWheel.pounds), selection: wholePounds, accessibilityTitle: "Weight in pounds")
                unitLabel("lbs")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var wholeKg: Binding<Int> {
        Binding(
            get: { WeightWheel.wholeKg(weightKg) },
            set: { weightKg = Double($0) }
        )
    }

    private var wholePounds: Binding<Int> {
        Binding(
            get: { WeightWheel.wholePounds(fromKg: weightKg) },
            set: { weightKg = WeightWheel.kg(fromPounds: $0) }
        )
    }

    private func unitLabel(_ text: String) -> some View {
        Text(text)
            .font(.title3)
            .foregroundStyle(.secondary)
    }
}

#Preview("Metric") {
    @Previewable @State var weight = 70.0
    WeightWheels(weightKg: $weight, units: .metric)
}

#Preview("Imperial") {
    @Previewable @State var weight = 70.0
    WeightWheels(weightKg: $weight, units: .imperial)
}
