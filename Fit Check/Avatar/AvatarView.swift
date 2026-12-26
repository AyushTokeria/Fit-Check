import SwiftUI

struct AvatarView: View {
    enum Style {
        case full
        case neutral
    }

    let appearance: AvatarAppearance
    var style = Style.full
    var pose = AvatarPose.standing
    var facePhoto: Image?

    static let aspectRatio: CGFloat = 0.42

    var body: some View {
        GeometryReader { geometry in
            figure(AvatarLayout(size: geometry.size, bodyType: appearance.bodyType))
        }
        .aspectRatio(Self.aspectRatio, contentMode: .fit)
    }

    private var skin: Color {
        style == .neutral ? Color(hex: 0xC4C7CC) : Color(hex: appearance.skinTone.hex)
    }

    private var top: Color {
        style == .neutral ? Color(hex: 0x9DA1A8) : Color(hex: 0x8A8F98)
    }

    private var trousers: Color {
        style == .neutral ? Color(hex: 0x6E727A) : Color(hex: 0x3A4252)
    }

    private var shoes: Color {
        style == .neutral ? Color(hex: 0x555960) : Color(hex: 0x2B2B2B)
    }

    private func figure(_ layout: AvatarLayout) -> some View {
        ZStack(alignment: .topLeading) {
            leg(layout, side: -1)
            leg(layout, side: 1)
            pelvis(layout)
            neck(layout)
            tee(layout)
            arm(layout, side: -1)
            arm(layout, side: 1)
            AvatarHead(
                layout: layout,
                appearance: appearance,
                neutral: style == .neutral,
                skin: skin,
                facePhoto: facePhoto
            )
        }
        .frame(width: layout.size.width, height: layout.size.height, alignment: .topLeading)
        .offset(y: -pose.bob * layout.size.height * 0.006)
    }

    private func leg(_ layout: AvatarLayout, side: CGFloat) -> some View {
        ZStack(alignment: .bottom) {
            LegShape()
                .fill(trousers)
                .overlay { LegShape().stroke(trousers, style: StrokeStyle(lineWidth: 5, lineJoin: .round)) }
            RoundedRectangle(cornerRadius: layout.legWidth * 0.25)
                .fill(shoes)
                .frame(width: layout.legWidth * 0.95, height: layout.legLength * 0.05)
        }
        .frame(width: layout.legWidth, height: layout.legLength)
        .rotationEffect(.degrees(side * pose.legSwing), anchor: .top)
        .position(x: layout.centerX + side * layout.legJointX, y: layout.hipY + layout.legLength / 2)
    }

    private func pelvis(_ layout: AvatarLayout) -> some View {
        BodyBand(layout: layout, top: layout.hemY - 2, bottom: layout.hipY + layout.size.height * 0.045)
            .fill(trousers)
    }

    private func neck(_ layout: AvatarLayout) -> some View {
        Rectangle()
            .fill(skin)
            .frame(width: layout.neckWidth, height: layout.shoulderY - layout.neckTop + 6)
            .position(x: layout.centerX, y: (layout.neckTop + layout.shoulderY + 6) / 2)
    }

    private func tee(_ layout: AvatarLayout) -> some View {
        BodyBand(layout: layout, top: layout.shoulderY - 2, bottom: layout.hemY)
            .fill(top)
            .overlay {
                BodyBand(layout: layout, top: layout.shoulderY - 2, bottom: layout.hemY)
                    .stroke(top, style: StrokeStyle(lineWidth: 6, lineJoin: .round))
            }
    }

    private func arm(_ layout: AvatarLayout, side: CGFloat) -> some View {
        let angle = -side * AvatarPose.restingArmDegrees + side * pose.armSwing
        return ZStack(alignment: .top) {
            Capsule().fill(skin)
            RoundedRectangle(cornerRadius: layout.armWidth * 0.45)
                .fill(top)
                .frame(width: layout.armWidth * 1.12, height: layout.armLength * 0.36)
        }
        .frame(width: layout.armWidth, height: layout.armLength)
        .rotationEffect(.degrees(angle), anchor: .top)
        .position(x: layout.centerX + side * layout.armJointX, y: layout.armJointY + layout.armLength / 2)
    }
}

struct LegShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let inset = rect.width * 0.14
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + inset, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct BodyBand: Shape {
    let layout: AvatarLayout
    let top: CGFloat
    let bottom: CGFloat

    func path(in rect: CGRect) -> Path {
        let steps = 12
        let ys = (0...steps).map { top + (bottom - top) * CGFloat($0) / CGFloat(steps) }
        var path = Path()
        path.move(to: CGPoint(x: layout.centerX - layout.halfWidth(at: ys[0]), y: ys[0]))
        for y in ys {
            path.addLine(to: CGPoint(x: layout.centerX + layout.halfWidth(at: y), y: y))
        }
        for y in ys.reversed() {
            path.addLine(to: CGPoint(x: layout.centerX - layout.halfWidth(at: y), y: y))
        }
        path.closeSubpath()
        return path
    }
}
