/// The bundled USDZ files. Every piece is skinned to the same skeleton, so posing them alike keeps them aligned.
nonisolated enum AvatarPiece: String, CaseIterable, Sendable {
    case body = "AvatarBody"
    case head = "AvatarHead"
    case face = "AvatarFace"
    case hair = "AvatarHair"
    case tShirt = "StarterTShirt"
    case jeans = "StarterJeans"
    case sneakers = "StarterSneakers"
}
