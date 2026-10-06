import UIKit
import Vision

nonisolated enum SelfieProcessor {
    static let outputSide = 512
    private static let maxWorkingSide: CGFloat = 1600

    @concurrent
    static func process(_ image: UIImage) async -> Data? {
        guard let upright = uprightImage(image) else { return nil }
        let size = CGSize(width: upright.width, height: upright.height)
        let crop = detectLargestFace(in: upright).map { FaceCrop.cropRect(face: $0, imageSize: size) }
            ?? FaceCrop.fallbackRect(imageSize: size)
        guard let cropped = upright.cropping(to: crop.integral) else { return nil }

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let side = CGFloat(outputSide)
        let output = UIGraphicsImageRenderer(size: CGSize(width: side, height: side), format: format).image { _ in
            UIImage(cgImage: cropped).draw(in: CGRect(x: 0, y: 0, width: side, height: side))
        }
        return output.jpegData(compressionQuality: 0.85)
    }

    private static func uprightImage(_ image: UIImage) -> CGImage? {
        let longest = max(image.size.width, image.size.height)
        let scale = longest > maxWorkingSide ? maxWorkingSide / longest : 1
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format)
            .image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
            .cgImage
    }

    private static func detectLargestFace(in image: CGImage) -> CGRect? {
        let request = VNDetectFaceRectanglesRequest()
        let handler = VNImageRequestHandler(cgImage: image)
        guard (try? handler.perform([request])) != nil else { return nil }
        return request.results?
            .max { $0.boundingBox.width * $0.boundingBox.height < $1.boundingBox.width * $1.boundingBox.height }?
            .boundingBox
    }
}
