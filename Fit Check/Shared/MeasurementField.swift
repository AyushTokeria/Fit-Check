import SwiftUI

struct MeasurementField: View {
    let kind: MeasurementKind
    @Binding var text: String
    let units: MeasurementUnits
    let errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(kind.displayName)
                Spacer()
                TextField("0", text: $text)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 80)
                Text(units.symbol)
                    .foregroundStyle(.secondary)
            }
            if let errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
    }
}

#Preview {
    @Previewable @State var text = "82"
    Form {
        MeasurementField(kind: .waist, text: $text, units: .metric, errorMessage: nil)
        MeasurementField(kind: .hips, text: .constant("9999"), units: .metric, errorMessage: "Enter a value between 40 and 200 cm.")
    }
}
