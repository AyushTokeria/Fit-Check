import RealityKit
import simd

/// The assembled avatar: all pieces under one root, posed and scaled together.
@MainActor
final class AvatarFigure {
    nonisolated enum LoadError: Error {
        case missingSkeleton(AvatarPiece)
    }

    private struct SkinnedPart {
        let model: ModelEntity
        let joints: [String]
        let restTransforms: [Transform]
    }

    let root = Entity()
    private var parts: [SkinnedPart] = []

    init(pieces: [AvatarPiece] = AvatarPiece.allCases) async throws {
        for piece in pieces {
            let entity = try await Entity(named: piece.rawValue, in: .main)
            let models = Self.skinnedModels(in: entity)
            guard !models.isEmpty else { throw LoadError.missingSkeleton(piece) }
            parts += models.map { model in
                SkinnedPart(
                    model: model,
                    joints: model.jointNames.map(Self.shortName),
                    restTransforms: model.jointTransforms
                )
            }
            root.addChild(entity)
        }
        apply(.standing)
    }

    var jointNames: [[String]] {
        parts.map(\.joints)
    }

    func setHeight(cm: Double) {
        root.scale = SIMD3(repeating: AvatarHeight.scale(cm: cm))
    }

    func apply(_ pose: FigurePose) {
        for part in parts {
            part.model.jointTransforms = zip(part.joints, part.restTransforms).map { joint, rest in
                var transform = rest
                transform.rotation = rest.rotation * pose.rotation(for: joint)
                return transform
            }
        }
    }

    /// RealityKit names joints by path, such as "hips/spine/chest".
    private static func shortName(_ path: String) -> String {
        path.split(separator: "/").last.map(String.init) ?? path
    }

    private static func skinnedModels(in entity: Entity) -> [ModelEntity] {
        let own = (entity as? ModelEntity).flatMap { $0.jointNames.isEmpty ? nil : $0 }
        return (own.map { [$0] } ?? []) + entity.children.flatMap { skinnedModels(in: $0) }
    }
}
