import Foundation

nonisolated struct FaceEditPlan: Equatable {
    let source: FaceSource
    let savesNewPhoto: Bool
    let deletesExistingPhoto: Bool

    static func make(source: FaceSource, hasNewPhoto: Bool, existingPhotoID: UUID?) -> FaceEditPlan? {
        switch source {
        case .selfie:
            if hasNewPhoto {
                return FaceEditPlan(source: .selfie, savesNewPhoto: true, deletesExistingPhoto: existingPhotoID != nil)
            }
            guard existingPhotoID != nil else { return nil }
            return FaceEditPlan(source: .selfie, savesNewPhoto: false, deletesExistingPhoto: false)
        case .custom:
            return FaceEditPlan(source: .custom, savesNewPhoto: false, deletesExistingPhoto: existingPhotoID != nil)
        }
    }
}
