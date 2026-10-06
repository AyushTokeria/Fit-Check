import SwiftUI

struct AvatarHead: View {
    let layout: AvatarLayout
    let appearance: AvatarAppearance
    let neutral: Bool
    let skin: Color
    let facePhoto: Image?

    private var face: FaceCustomisation { appearance.face }
    private var headW: CGFloat { layout.headWidth(for: face.faceShape) }
    private var headH: CGFloat { layout.headHeight }
    private var hair: Color { Color(hex: face.hairColour.hex) }
    private var shade: Color { skin.mix(with: .black, by: 0.22) }

    var body: some View {
        ZStack {
            if let facePhoto, !neutral {
                facePhoto
                    .resizable()
                    .scaledToFill()
                    .frame(width: headH * 1.05, height: headH * 1.05)
                    .clipShape(Circle())
            } else {
                drawnHead
            }
        }
        .frame(width: headW, height: headH)
        .position(x: layout.centerX, y: layout.headCenterY)
    }

    private var drawnHead: some View {
        ZStack {
            if !neutral { hairBack }
            if !neutral { ears }
            headShape.fill(skin)
            if !neutral {
                eyes
                nose
                mouth
                hairFront
                eyebrows
            }
        }
    }

    private var headShape: some Shape {
        AnyShape(face.faceShape == .square
            ? AnyShape(RoundedRectangle(cornerRadius: headW * 0.36))
            : face.faceShape == .heart ? AnyShape(HeartFace()) : AnyShape(Ellipse()))
    }

    private var ears: some View {
        let width: CGFloat = switch face.earStyle {
        case .small: headW * 0.09
        case .medium: headW * 0.13
        case .large: headW * 0.18
        }
        return ZStack {
            Capsule().fill(skin).frame(width: width, height: headH * 0.22).offset(x: -headW / 2, y: headH * 0.06)
            Capsule().fill(skin).frame(width: width, height: headH * 0.22).offset(x: headW / 2, y: headH * 0.06)
        }
    }

    private var eyes: some View {
        ZStack {
            ForEach([-1.0, 1.0], id: \.self) { side in
                ZStack {
                    Ellipse().fill(.white).frame(width: headW * 0.2, height: headH * 0.1)
                    Circle().fill(Color(hex: face.eyeColour.hex)).frame(width: headH * 0.085)
                    Circle().fill(.black.opacity(0.85)).frame(width: headH * 0.04)
                }
                .offset(x: side * headW * 0.2, y: -headH * 0.02)
            }
        }
    }

    private var eyebrows: some View {
        let offset: CGFloat = switch face.eyebrowPosition {
        case .low: headH * 0.03
        case .mid: 0
        case .high: -headH * 0.04
        }
        let thickness: CGFloat = switch face.eyebrowStyle {
        case .thick: headH * 0.04
        case .thin: headH * 0.016
        case .straight, .arched: headH * 0.026
        }
        let colour = Color(hex: face.eyebrowColour.hex)
        return ZStack {
            ForEach([-1.0, 1.0], id: \.self) { side in
                Group {
                    if face.eyebrowStyle == .arched {
                        ArchedBrow().stroke(colour, style: StrokeStyle(lineWidth: thickness, lineCap: .round))
                            .frame(width: headW * 0.22, height: headH * 0.04)
                    } else {
                        Capsule().fill(colour).frame(width: headW * 0.22, height: thickness)
                    }
                }
                .offset(x: side * headW * 0.2, y: -headH * 0.12 + offset)
            }
        }
    }

    private var nose: some View {
        Group {
            switch face.noseStyle {
            case .small:
                Capsule().fill(shade.opacity(0.8)).frame(width: headW * 0.07, height: headH * 0.11)
            case .medium:
                Capsule().fill(shade.opacity(0.8)).frame(width: headW * 0.1, height: headH * 0.15)
            case .wide:
                Ellipse().fill(shade.opacity(0.8)).frame(width: headW * 0.2, height: headH * 0.12)
            case .pointed:
                NoseTriangle().fill(shade.opacity(0.8)).frame(width: headW * 0.11, height: headH * 0.16)
            }
        }
        .offset(y: headH * 0.14)
    }

    private var mouth: some View {
        MouthCurve()
            .stroke(skin.mix(with: .red, by: 0.35).mix(with: .black, by: 0.15), style: StrokeStyle(lineWidth: headH * 0.025, lineCap: .round))
            .frame(width: headW * 0.24, height: headH * 0.05)
            .offset(y: headH * 0.3)
    }

    @ViewBuilder
    private var hairBack: some View {
        switch face.hairStyle {
        case .long:
            RoundedRectangle(cornerRadius: headW * 0.45)
                .fill(hair)
                .frame(width: headW * 1.2, height: headH * 1.7)
                .offset(y: headH * 0.3)
        case .afro:
            Circle().fill(hair).frame(width: headW * 1.9, height: headW * 1.9).offset(y: -headH * 0.2)
        case .bun:
            Circle().fill(hair).frame(width: headW * 0.4, height: headW * 0.4).offset(y: -headH * 0.56)
        case .curly:
            ForEach(0..<7, id: \.self) { index in
                let angle = Double(index) / 6 * .pi
                Circle().fill(hair)
                    .frame(width: headW * 0.36, height: headW * 0.36)
                    .offset(x: -cos(angle) * headW * 0.56, y: -sin(angle) * headH * 0.5 + headH * 0.02)
            }
        case .bald, .buzzed, .short, .medium:
            EmptyView()
        }
    }

    @ViewBuilder
    private var hairFront: some View {
        switch face.hairStyle {
        case .bald:
            EmptyView()
        case .buzzed:
            cap(coverage: 0.28).opacity(0.55)
        case .short, .bun, .curly, .afro:
            cap(coverage: 0.35)
        case .medium:
            ZStack {
                cap(coverage: 0.38)
                Rectangle().fill(hair).frame(width: headW * 0.12, height: headH * 0.5).offset(x: -headW * 0.47, y: -headH * 0.05)
                Rectangle().fill(hair).frame(width: headW * 0.12, height: headH * 0.5).offset(x: headW * 0.47, y: -headH * 0.05)
            }
        case .long:
            cap(coverage: 0.38)
        }
    }

    private func cap(coverage: CGFloat) -> some View {
        Ellipse()
            .fill(hair)
            .frame(width: headW * 1.04, height: headH * 1.02)
            .mask(alignment: .top) {
                Rectangle().frame(height: headH * 1.02 * coverage)
            }
            .offset(y: -headH * 0.005)
    }
}

private struct HeartFace: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.height * 0.38),
            control1: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.height * 0.9),
            control2: CGPoint(x: rect.minX, y: rect.height * 0.7)
        )
        path.addCurve(
            to: CGPoint(x: rect.maxX, y: rect.height * 0.38),
            control1: CGPoint(x: rect.minX, y: rect.minY - rect.height * 0.1),
            control2: CGPoint(x: rect.maxX, y: rect.minY - rect.height * 0.1)
        )
        path.addCurve(
            to: CGPoint(x: rect.midX, y: rect.maxY),
            control1: CGPoint(x: rect.maxX, y: rect.height * 0.7),
            control2: CGPoint(x: rect.maxX - rect.width * 0.18, y: rect.height * 0.9)
        )
        return path
    }
}

private struct ArchedBrow: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.midX, y: rect.minY - rect.height * 0.8))
        return path
    }
}

private struct NoseTriangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct MouthCurve: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY), control: CGPoint(x: rect.midX, y: rect.maxY * 1.6))
        return path
    }
}
