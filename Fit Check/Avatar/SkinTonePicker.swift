import SwiftUI

struct SkinTonePicker: View {
    @Binding var selection: SkinTone

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 5)

    var body: some View {
        VStack(spacing: 12) {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(SkinTone.all) { tone in
                    Button {
                        selection = tone
                    } label: {
                        Circle()
                            .fill(Color(hex: tone.hex))
                            .frame(width: 52, height: 52)
                            .overlay {
                                Circle().stroke(.primary.opacity(0.15), lineWidth: 1)
                            }
                            .padding(4)
                            .overlay {
                                if selection == tone {
                                    Circle().stroke(.tint, lineWidth: 3)
                                }
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tone.name)
                    .accessibilityAddTraits(selection == tone ? .isSelected : [])
                }
            }
            Text(selection.name)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    @Previewable @State var tone = SkinTone.default
    SkinTonePicker(selection: $tone)
        .padding()
}
