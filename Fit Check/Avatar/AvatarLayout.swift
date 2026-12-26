import CoreGraphics

nonisolated struct AvatarLayout: Equatable {
    let size: CGSize
    let bodyType: BodyType

    private var shoulderHalfFraction: CGFloat { bodyType == .masc ? 0.31 : 0.26 }
    private var waistHalfFraction: CGFloat { bodyType == .masc ? 0.235 : 0.19 }
    private var hipHalfFraction: CGFloat { bodyType == .masc ? 0.25 : 0.28 }

    var centerX: CGFloat { size.width / 2 }
    var headHeight: CGFloat { size.height * 0.18 }
    var headCenterY: CGFloat { size.height * 0.095 }
    var neckTop: CGFloat { size.height * 0.165 }
    var shoulderY: CGFloat { size.height * 0.225 }
    var waistY: CGFloat { size.height * 0.41 }
    var hemY: CGFloat { size.height * 0.47 }
    var hipY: CGFloat { size.height * 0.54 }
    var footY: CGFloat { size.height * 0.985 }

    var shoulderHalf: CGFloat { size.width * shoulderHalfFraction }
    var waistHalf: CGFloat { size.width * waistHalfFraction }
    var hipHalf: CGFloat { size.width * hipHalfFraction }

    var armWidth: CGFloat { size.width * 0.10 }
    var armLength: CGFloat { size.height * 0.30 }
    var armJointX: CGFloat { shoulderHalf * 0.97 }
    var armJointY: CGFloat { shoulderY + size.height * 0.015 }

    var legWidth: CGFloat { hipHalf * 0.86 }
    var legLength: CGFloat { footY - hipY }
    var legJointX: CGFloat { hipHalf * 0.5 }

    var neckWidth: CGFloat { size.width * 0.12 }

    func halfWidth(at y: CGFloat) -> CGFloat {
        if y <= shoulderY { return shoulderHalf }
        if y <= waistY {
            let t = (y - shoulderY) / (waistY - shoulderY)
            return shoulderHalf + (waistHalf - shoulderHalf) * t
        }
        if y <= hipY {
            let t = (y - waistY) / (hipY - waistY)
            return waistHalf + (hipHalf - waistHalf) * t
        }
        return hipHalf
    }

    func headWidth(for shape: FaceShape) -> CGFloat {
        let ratio: CGFloat = switch shape {
        case .oval: 0.78
        case .round: 0.92
        case .square: 0.80
        case .heart: 0.84
        case .long: 0.70
        }
        return headHeight * ratio
    }
}
