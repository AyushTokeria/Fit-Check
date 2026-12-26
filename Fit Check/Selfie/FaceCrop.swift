import CoreGraphics

nonisolated enum FaceCrop {
    static let faceScale: CGFloat = 1.9
    static let upwardNudge: CGFloat = 0.05

    static func cropRect(face normalisedFace: CGRect, imageSize: CGSize) -> CGRect {
        let width = imageSize.width
        let height = imageSize.height
        let face = CGRect(
            x: normalisedFace.minX * width,
            y: (1 - normalisedFace.maxY) * height,
            width: normalisedFace.width * width,
            height: normalisedFace.height * height
        )
        let side = min(max(face.width, face.height) * faceScale, min(width, height))
        let x = clamp(face.midX - side / 2, 0, width - side)
        let y = clamp(face.midY - side / 2 - side * upwardNudge, 0, height - side)
        return CGRect(x: x, y: y, width: side, height: side)
    }

    static func fallbackRect(imageSize: CGSize) -> CGRect {
        let side = min(imageSize.width, imageSize.height)
        return CGRect(
            x: (imageSize.width - side) / 2,
            y: (imageSize.height - side) / 2,
            width: side,
            height: side
        )
    }

    private static func clamp(_ value: CGFloat, _ lower: CGFloat, _ upper: CGFloat) -> CGFloat {
        min(max(value, lower), max(lower, upper))
    }
}
