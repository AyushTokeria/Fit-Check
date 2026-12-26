import SwiftUI

struct OptionList<Value: Hashable>: View {
    let options: [Value]
    let title: (Value) -> String
    @Binding var selection: Value?

    var body: some View {
        VStack(spacing: 12) {
            ForEach(options, id: \.self) { option in
                Button {
                    selection = option
                } label: {
                    HStack {
                        Text(title(option))
                        Spacer()
                        if selection == option {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(.tint)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(.quaternary, in: .rect(cornerRadius: 12))
                    .overlay {
                        if selection == option {
                            RoundedRectangle(cornerRadius: 12).stroke(.tint, lineWidth: 2)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selection == option ? .isSelected : [])
            }
        }
    }
}

#Preview {
    @Previewable @State var selection: Region? = .uk
    OptionList(options: Region.allCases, title: \.displayName, selection: $selection)
        .padding()
}
