nonisolated enum CameraAuthorization {
    case notDetermined
    case authorized
    case denied
    case restricted
}

nonisolated enum CameraAvailability: Equatable {
    case available
    case denied
    case unavailable
}

nonisolated enum CameraAccess {
    static func availability(hasFrontCamera: Bool, authorization: CameraAuthorization) -> CameraAvailability {
        guard hasFrontCamera else { return .unavailable }
        switch authorization {
        case .authorized, .notDetermined: return .available
        case .denied, .restricted: return .denied
        }
    }
}
