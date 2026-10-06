import SwiftUI

enum FadeStyle {
    static let duration = 0.9

    static var animation: Animation {
        .easeIn(duration: duration)
    }
}

private struct FadeInModifier: ViewModifier {
    let delay: Double
    @State private var isVisible = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(isVisible || reduceMotion ? 1 : 0)
            .onAppear {
                withAnimation(FadeStyle.animation.delay(delay)) {
                    isVisible = true
                }
            }
    }
}

extension View {
    func fadeIn(delay: Double = 0) -> some View {
        modifier(FadeInModifier(delay: delay))
    }
}
