//
//  StudioSceneView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import SwiftUI

enum StudioSubject: String, CaseIterable, Identifiable {
    case logo = "Logo"
    case vampire = "Vampir"
    case guardian = "Wächter"

    var id: Self { self }
}

@MainActor
final class StudioCapture {
    weak var view: ARView?
    var preparation: Task<Void, Never>?

    func snapshot() async -> UIImage? {
        await preparation?.value
        guard let view, view.window != nil, !view.bounds.isEmpty else {
            return nil
        }
        return await withCheckedContinuation { continuation in
            view.snapshot(saveToHDR: false) { image in
                continuation.resume(returning: image)
            }
        }
    }
}

struct StudioSceneView: UIViewRepresentable {
    let capture: StudioCapture
    let subject: StudioSubject
    let level: GameLevel?
    let usesEnvironment: Bool
    let accent: UIColor
    let background: UIColor
    let rotation: Float
    var shopCharacter: VampireCharacter? = nil

    final class Coordinator {
        var scene: StudioSceneView?
        weak var subjectEntity: Entity?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> ARView {
        let view = ARView(
            frame: .zero,
            cameraMode: .nonAR,
            automaticallyConfigureSession: false
        )
        view.isUserInteractionEnabled = false
        capture.view = view
        return view
    }

    func updateUIView(_ view: ARView, context: Context) {
        let coordinator = context.coordinator
        let previous = coordinator.scene
        coordinator.scene = self
        let needsScene =
            previous?.level?.id != level?.id || previous?.subject != subject
            || previous?.usesEnvironment != usesEnvironment
            || previous?.accent != accent
            || previous?.background != background
            || previous?.shopCharacter != shopCharacter

        if needsScene {
            capture.preparation?.cancel()
            capture.preparation = Task { @MainActor in
                await buildScene(in: view, coordinator: coordinator)
            }
        } else {
            coordinator.subjectEntity?.orientation = simd_quatf(
                angle: rotation,
                axis: [0, 1, 0]
            )
        }
    }

    static func dismantleUIView(_ view: ARView, coordinator: Coordinator) {
        guard let capture = coordinator.scene?.capture, capture.view === view
        else { return }
        capture.preparation?.cancel()
        capture.preparation = nil
        capture.view = nil
    }

    @MainActor
    private func buildScene(in view: ARView, coordinator: Coordinator) async {
        let backdrop = usesEnvironment ? level : nil
        var sky: ARView.Environment.Background = .color(background)
        if let asset = backdrop?.theme.skyboxAsset,
            let skybox = try? await EnvironmentResource(
                named: asset,
                in: .main,
                skyboxMode: .preserve
            )
        {
            sky = .skybox(skybox)
        } else if let backdrop {
            sky = .color(UIColor(gameHex: backdrop.theme.skyHorizon))
        }

        let model: Entity?
        switch subject {
        case .logo:
            model = nil
        case .vampire:
            model =
                await loadModel(
                    named: shopCharacter == nil ? level?.vampireModelAsset : nil
                )
                ?? createVampireCharacter(
                    cloakColor: accent,
                    character: shopCharacter ?? .classic
                )
        case .guardian:
            let patrol = level?.patrols.first
            let imported = await loadModel(named: patrol?.modelAsset)
            model =
                CryptGuardian(
                    center: .zero,
                    radius: .zero,
                    startingAngle: 0,
                    angularSpeed: 0,
                    armorColor: accent,
                    model: imported
                ).entity
        }

        guard !Task.isCancelled else { return }
        let stage = AnchorEntity(world: .zero)
        if let backdrop {
            stage.addChild(CryptEnvironment.make(for: backdrop))
        }
        if let model {
            model.orientation = simd_quatf(
                angle: coordinator.scene?.rotation ?? rotation,
                axis: [0, 1, 0]
            )
            stage.addChild(model)
        }

        let camera = PerspectiveCamera()
        camera.camera.fieldOfViewInDegrees = model == nil ? 48 : 34
        if model == nil {
            camera.look(
                at: [0, 0.6, -0.5],
                from: [0, 4.0, 6.7],
                relativeTo: nil
            )
        } else {
            camera.look(
                at: [0, 0.71, 0],
                from: [0, 1.15, 3.2],
                relativeTo: nil
            )
        }
        stage.addChild(camera)

        let key = DirectionalLight()
        key.light.color = UIColor(red: 1, green: 0.88, blue: 0.81, alpha: 1)
        key.light.intensity = 2300
        key.look(at: [0, 0.8, 0], from: [-2, 4, 3], relativeTo: nil)
        stage.addChild(key)

        let rim = DirectionalLight()
        rim.light.color =
            level.map { UIColor(gameHex: $0.theme.moonlight) } ?? .systemIndigo
        rim.light.intensity = 1600
        rim.look(at: [0, 0.8, 0], from: [2, 3, -3], relativeTo: nil)
        stage.addChild(rim)

        view.environment.background = sky
        view.scene.anchors.removeAll()
        view.scene.addAnchor(stage)
        coordinator.subjectEntity = model
    }

    @MainActor
    private func loadModel(named name: String?) async -> Entity? {
        guard let name else { return nil }
        return try? await Entity(named: name, in: .main)
    }
}
