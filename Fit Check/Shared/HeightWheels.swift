import SwiftUI

struct HeightWheels: View {
    @Binding var heightCm: Double
    let units: MeasurementUnits

    var body: some View {
        HStack(spacing: 8) {
            switch units {
            case .metric:
                WheelPicker(values: Array(HeightWheel.centimetres), selection: wholeCm, accessibilityTitle: "Height in centimetres")
                unitLabel("cm")
            case .imperial:
                WheelPicker(values: Array(HeightWheel.feet), selection: feet, accessibilityTitle: "Feet")
                unitLabel("ft")
                WheelPicker(
                    values: Array(HeightWheel.inches(forFeet: feet.wrappedValue)),
                    selection: inches,
                    accessibilityTitle: "Inches"
                )
                .id(feet.wrappedValue)
                unitLabel("in")
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var wholeCm: Binding<Int> {
        Binding(
            get: { HeightWheel.wholeCm(heightCm) },
            set: { heightCm = Double($0) }
        )
    }

    private var feet: Binding<Int> {
        Binding(
            get: { HeightWheel.feetAndInches(cm: heightCm).feet },
            set: { heightCm = HeightWheel.cm(settingFeet: $0, in: heightCm) }
        )
    }

    private var inches: Binding<Int> {
        Binding(
            get: { HeightWheel.feetAndInches(cm: heightCm).inches },
            set: { heightCm = HeightWheel.cm(settingInches: $0, in: heightCm) }
        )
    }

    private func unitLabel(_ text: String) -> some View {
        Text(text)
            .font(.title3)
            .foregroundStyle(.secondary)
    }
}

#Preview("Metric") {
    @Previewable @State var height = 170.0
    HeightWheels(heightCm: $height, units: .metric)
}

#Preview("Imperial") {
    @Previewable @State var height = 170.0
    HeightWheels(heightCm: $height, units: .imperial)
}
