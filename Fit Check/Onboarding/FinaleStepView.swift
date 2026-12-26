import SwiftUI

struct FinaleStepView: View {
    let appearance: AvatarAppearance
    let facePhoto: Image?
    let onFinished: () -> Void

    @State private var start = Date()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let heightFraction: CGFloat = 0.62

    var body: some View {
        TimelineView(.animation) { context in
            let time = reduceMotion ? WalkOnTimeline.walkDuration : context.date.timeIntervalSince(start)
            let frame = WalkOnTimeline.frame(at: time)
            GeometryReader { geometry in
                let finalHeight = geometry.size.height * Self.heightFraction
                let height = finalHeight * frame.scale
                let baseline = geometry.size.height / 2 + finalHeight / 2 - frame.rise * geometry.size.height
                ZStack {
                    ReadyWords()
                    AvatarView(appearance: appearance, pose: frame.pose, facePhoto: facePhoto)
                        .frame(height: height)
                        .position(x: geometry.size.width / 2, y: baseline - height / 2)
                }
            }
        }
        .task {
            let wait = reduceMotion ? 1.2 : WalkOnTimeline.totalDuration
            try? await Task.sleep(for: .seconds(wait))
            if !Task.isCancelled {
                onFinished()
            }
        }
    }
}

#Preview {
    FinaleStepView(appearance: AvatarAppearance(bodyType: .fem), facePhoto: nil, onFinished: {})
        .padding()
}
