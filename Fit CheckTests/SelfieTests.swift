import CoreGraphics
import Testing
@testable import Fit_Check

struct CameraAccessTests {

    @Test func aDeviceWithoutAFrontCameraIsUnavailableWhateverThePermission() {
        for authorization in [CameraAuthorization.notDetermined, .authorized, .denied, .restricted] {
            #expect(CameraAccess.availability(hasFrontCamera: false, authorization: authorization) == .unavailable)
        }
    }

    @Test func authorisedAndUndecidedCamerasCanBeUsed() {
        #expect(CameraAccess.availability(hasFrontCamera: true, authorization: .authorized) == .available)
        #expect(CameraAccess.availability(hasFrontCamera: true, authorization: .notDetermined) == .available)
    }

    @Test func deniedAndRestrictedCamerasAreReportedAsDenied() {
        #expect(CameraAccess.availability(hasFrontCamera: true, authorization: .denied) == .denied)
        #expect(CameraAccess.availability(hasFrontCamera: true, authorization: .restricted) == .denied)
    }

}

struct FaceCropTests {

    private let landscape = CGSize(width: 4000, height: 3000)
    private let portrait = CGSize(width: 3000, height: 4000)

    private func face(centerX: CGFloat, centerY: CGFloat, size: CGFloat) -> CGRect {
        CGRect(x: centerX - size / 2, y: centerY - size / 2, width: size, height: size)
    }

    private func isInside(_ rect: CGRect, _ size: CGSize) -> Bool {
        rect.minX >= 0 && rect.minY >= 0 && rect.maxX <= size.width + 0.001 && rect.maxY <= size.height + 0.001
    }

    @Test func theCropIsASquareAroundACentredFace() {
        let rect = FaceCrop.cropRect(face: face(centerX: 0.5, centerY: 0.5, size: 0.2), imageSize: landscape)
        #expect(abs(rect.width - rect.height) < 0.001)
        #expect(abs(rect.midX - landscape.width / 2) < 0.001)
        #expect(isInside(rect, landscape))
    }

    @Test func theCropIsBiggerThanTheFaceSoHairIsIncluded() {
        let normalised = face(centerX: 0.5, centerY: 0.5, size: 0.2)
        let rect = FaceCrop.cropRect(face: normalised, imageSize: landscape)
        let faceWidth = normalised.width * landscape.width
        #expect(rect.width > faceWidth * 1.5)
    }

    @Test func theCropContainsAFaceThatIsNotNearTheEdges() {
        let normalised = face(centerX: 0.5, centerY: 0.5, size: 0.15)
        let rect = FaceCrop.cropRect(face: normalised, imageSize: landscape)
        let pixels = CGRect(
            x: normalised.minX * landscape.width,
            y: (1 - normalised.maxY) * landscape.height,
            width: normalised.width * landscape.width,
            height: normalised.height * landscape.height
        )
        #expect(rect.contains(pixels))
    }

    @Test func theCropSitsSlightlyAboveTheFaceCentre() {
        let rect = FaceCrop.cropRect(face: face(centerX: 0.5, centerY: 0.5, size: 0.15), imageSize: landscape)
        #expect(rect.midY < landscape.height / 2)
    }

    @Test func aFaceAtAnEdgeIsClampedInsideTheImage() {
        for centre in [(0.02, 0.5), (0.98, 0.5), (0.5, 0.02), (0.5, 0.98), (0.02, 0.02), (0.98, 0.98)] {
            let rect = FaceCrop.cropRect(
                face: face(centerX: centre.0, centerY: centre.1, size: 0.2),
                imageSize: landscape
            )
            #expect(isInside(rect, landscape))
            #expect(abs(rect.width - rect.height) < 0.001)
        }
    }

    @Test func aHugeFaceCannotMakeTheCropBiggerThanTheImage() {
        let rect = FaceCrop.cropRect(face: face(centerX: 0.5, centerY: 0.5, size: 0.9), imageSize: landscape)
        #expect(rect.width <= landscape.height + 0.001)
        #expect(isInside(rect, landscape))
    }

    @Test func everyFacePositionAndSizeGivesAValidSquareInBothOrientations() {
        for size in [landscape, portrait] {
            for x in stride(from: 0.0, through: 1.0, by: 0.25) {
                for y in stride(from: 0.0, through: 1.0, by: 0.25) {
                    for faceSize in [0.05, 0.2, 0.6, 1.0] {
                        let rect = FaceCrop.cropRect(face: face(centerX: x, centerY: y, size: faceSize), imageSize: size)
                        #expect(isInside(rect, size))
                        #expect(abs(rect.width - rect.height) < 0.001)
                        #expect(rect.width > 0)
                    }
                }
            }
        }
    }

    @Test func theFallbackIsTheLargestCentredSquare() {
        let wide = FaceCrop.fallbackRect(imageSize: landscape)
        #expect(wide == CGRect(x: 500, y: 0, width: 3000, height: 3000))
        let tall = FaceCrop.fallbackRect(imageSize: portrait)
        #expect(tall == CGRect(x: 0, y: 500, width: 3000, height: 3000))
        let square = FaceCrop.fallbackRect(imageSize: CGSize(width: 800, height: 800))
        #expect(square == CGRect(x: 0, y: 0, width: 800, height: 800))
    }

    @Test func theOutputIsASquareOfAFixedSize() {
        #expect(SelfieProcessor.outputSide == 512)
    }

}
