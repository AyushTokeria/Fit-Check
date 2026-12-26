import SwiftUI

struct OptionChips<Option: FaceOption>: View {
    @Binding var selection: Option
    @Environment(\.spelling) private var spelling

    private let columns = [GridItem(.adaptive(minimum: 84), spacing: 8)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
            ForEach(Array(Option.allCases)) { option in
                Button {
                    selection = option
                } label: {
                    Text(option.displayName(for: spelling))
                        .font(.subheadline.weight(.medium))
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            selection == option ? AnyShapeStyle(.tint.opacity(0.18)) : AnyShapeStyle(.quaternary),
                            in: .capsule
                        )
                        .overlay {
                            if selection == option {
                                Capsule().stroke(.tint, lineWidth: 2)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
    }
}

struct ColourSwatches<Option: ColourFaceOption>: View {
    @Binding var selection: Option
    @Environment(\.spelling) private var spelling

    private let columns = [GridItem(.adaptive(minimum: 44), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
            ForEach(Array(Option.allCases)) { option in
                Button {
                    selection = option
                } label: {
                    Circle()
                        .fill(Color(hex: option.hex))
                        .frame(width: 36, height: 36)
                        .overlay { Circle().stroke(.primary.opacity(0.15), lineWidth: 1) }
                        .padding(3)
                        .overlay {
                            if selection == option {
                                Circle().stroke(.tint, lineWidth: 3)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(option.displayName(for: spelling))
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
    }
}

#Preview {
    @Previewable @State var style = HairStyle.short
    @Previewable @State var colour = HairColour.brown
    VStack(alignment: .leading, spacing: 16) {
        OptionChips(selection: $style)
        ColourSwatches(selection: $colour)
    }
    .padding()
}
