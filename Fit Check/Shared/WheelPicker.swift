import SwiftUI

struct WheelPicker: View {
    let values: [Int]
    @Binding var selection: Int
    let accessibilityTitle: String
    var label: (Int) -> String = { String($0) }

    private let rowHeight: CGFloat = 48
    @State private var isExpanded = false

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical) {
                LazyVStack(spacing: 0) {
                    ForEach(WheelAppearance.displayOrder(values), id: \.self) { value in
                        row(value)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollPosition(id: position, anchor: .top)
            .scrollTargetBehavior(.viewAligned)
            .contentMargins(.vertical, rowHeight * 2, for: .scrollContent)
            .scrollIndicators(.hidden)
            .onScrollPhaseChange { _, phase in
                isExpanded = phase == .tracking || phase == .interacting || phase == .decelerating
            }
            .onAppear {
                proxy.scrollTo(selection, anchor: .top)
            }
        }
        .animation(.easeOut(duration: 0.2), value: isExpanded)
        .frame(width: 90, height: rowHeight * 5)
        .sensoryFeedback(.selection, trigger: selection)
        .accessibilityElement()
        .accessibilityLabel(accessibilityTitle)
        .accessibilityValue(label(selection))
        .accessibilityAdjustableAction(adjust)
    }

    private var position: Binding<Int?> {
        Binding(
            get: { selection },
            set: { if let value = $0 { selection = value } }
        )
    }

    private func row(_ value: Int) -> some View {
        let height = rowHeight
        let expanded = isExpanded
        return Text(label(value))
            .font(.system(size: 34, weight: .semibold).monospacedDigit())
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .visualEffect { content, proxy in
                let center = height / 2
                let distance = abs(proxy.frame(in: .scrollView).midY - center) / height
                return content
                    .opacity(WheelAppearance.opacity(distance: distance, expanded: expanded))
                    .scaleEffect(WheelAppearance.scale(distance: distance))
            }
            .id(value)
    }

    private func adjust(_ direction: AccessibilityAdjustmentDirection) {
        guard let index = values.firstIndex(of: selection) else { return }
        switch direction {
        case .increment:
            selection = values[min(index + 1, values.count - 1)]
        case .decrement:
            selection = values[max(index - 1, 0)]
        @unknown default:
            break
        }
    }
}

#Preview {
    @Previewable @State var selection = 170
    WheelPicker(values: Array(70...250), selection: $selection, accessibilityTitle: "Height")
}
