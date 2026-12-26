import AVFoundation
import UIKit

extension CameraAccess {
    static func current() -> CameraAvailability {
        let hasFrontCamera = UIImagePickerController.isSourceTypeAvailable(.camera)
            && UIImagePickerController.isCameraDeviceAvailable(.front)
        let authorization: CameraAuthorization = switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .authorized
        case .denied: .denied
        case .restricted: .restricted
        case .notDetermined: .notDetermined
        @unknown default: .denied
        }
        return availability(hasFrontCamera: hasFrontCamera, authorization: authorization)
    }
}
