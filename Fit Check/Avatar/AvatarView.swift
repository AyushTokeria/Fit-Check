import RealityKit
import simd
import SwiftUI

/// Shows the avatar on a stand. Drag to turn it, pinch to zoom.
struct AvatarView: View {
    let height: AvatarHeight

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var figure: AvatarFigure?
    @State private var loadFailed = false
    @State private var turn: Float = 0.35
    @State private var turnAtDragStart: Float?
    @State private var zoom: Float = 1
    @State private var zoomAtPinchStart: Float?

    var body: some View {
        Group {
            if let figure {
                AvatarStage(figure: figure, height: height, turn: turn, zoom: zoom, isAnimated: !reduceMotion)
                    .gesture(drag)
                    .simultaneousGesture(pinch)
            } else if loadFailed {
                ContentUnavailableView("Couldn't load your avatar", systemImage: "figure.stand")
            } else {
                ProgressView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(loadFailed ? "Couldn't load your avatar" : "Avatar, \(height.formatted) tall")
        .task {
            guard figure == nil else { return }
            do {
                figure = try await AvatarFigure()
            } catch is CancellationError {
                return
            } catch {
                loadFailed = true
            }
        }
    }

    private var drag: some Gesture {
        DragGesture()
            .onChanged { value in
                let start = turnAtDragStart ?? turn
                turnAtDragStart = start
                turn = start + Float(value.translation.width) * 0.01
            }
            .onEnded { _ in turnAtDragStart = nil }
    }

    private var pinch: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let start = zoomAtPinchStart ?? zoom
                zoomAtPinchStart = start
                zoom = min(max(start * Float(value.magnification), 1), 4)
            }
            .onEnded { _ in zoomAtPinchStart = nil }
    }
}

private struct AvatarStage: View {
    let figure: AvatarFigure
    let height: AvatarHeight
    let turn: Float
    let zoom: Float
    let isAnimated: Bool

    @State private var turntable = Entity()
    @State private var camera = PerspectiveCamera()
    @State private var animation = AnimationClock()

    private static let fieldOfView: Float = 28
    private static let fullBodyDistance: Float = 4.9

    var body: some View {
        RealityView { content in
            content.camera = .virtual

            let stand = ModelEntity(
                mesh: .generateCylinder(height: 0.03, radius: 0.42),
                materials: [SimpleMaterial(color: .lightGray, roughness: 0.9, isMetallic: false)]
            )
            stand.position.y = -0.015

            turntable.addChild(figure.root)
            content.add(stand)
            content.add(turntable)
            content.add(Self.light(intensity: 2600, from: [-1.6, 2.8, 2.6], castsShadow: true))
            content.add(Self.light(intensity: 900, from: [2.4, 1.6, 2.0], castsShadow: false))
            content.add(Self.light(intensity: 1200, from: [0.8, 2.4, -2.8], castsShadow: false))

            camera.camera.fieldOfViewInDegrees = Self.fieldOfView
            content.add(camera)

            _ = content.subscribe(to: SceneEvents.Update.self) { event in
                guard animation.isRunning else { return }
                animation.time += event.deltaTime
                figure.apply(.standing(at: animation.time))
            }
            refresh()
        } update: { _ in
            refresh()
        }
    }

    private func refresh() {
        figure.apply(height)
        turntable.orientation = simd_quatf(angle: turn, axis: [0, 1, 0])
        animation.isRunning = isAnimated

        // Zooming in drifts from the middle of the tallest avatar up to this avatar's face.
        let closeness = (zoom - 1) / 3
        let face = Float(height.metres) * 0.9
        let target: SIMD3<Float> = [0, 1.05 + (face - 1.05) * closeness, 0]
        let position = target + [0, 0.25 * (1 - closeness), Self.fullBodyDistance / zoom]
        camera.look(at: target, from: position, relativeTo: nil)
    }

    private static func light(intensity: Float, from position: SIMD3<Float>, castsShadow: Bool) -> DirectionalLight {
        let light = DirectionalLight()
        light.light.intensity = intensity
        light.look(at: [0, 0.9, 0], from: position, relativeTo: nil)
        if castsShadow {
            light.shadow = DirectionalLightComponent.Shadow(maximumDistance: 8, depthBias: 2)
        }
        return light
    }
}

/// Held by reference so advancing it each frame doesn't redraw the SwiftUI view.
@MainActor
private final class AnimationClock {
    var time: TimeInterval = 0
    var isRunning = true
}

#Preview {
    AvatarView(height: AvatarHeight(metres: AvatarHeight.reference))
}
