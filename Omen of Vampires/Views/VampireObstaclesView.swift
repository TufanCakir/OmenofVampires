//
//  VampireObstaclesView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import SwiftUI

struct VampireObstaclesView: View {
    @State private var vampireEntity: Entity?
    @State private var floorEntity: ModelEntity?

    var body: some View {
        RealityView { content in
            content.camera = .virtual

            // 1. Boden
            let floor = ModelEntity(
                mesh: .generatePlane(width: 20, depth: 20),
                materials: [
                    SimpleMaterial(
                        color: .init(white: 0.12, alpha: 1.0),
                        roughness: 0.9,
                        isMetallic: false
                    )
                ]
            )
            floor.generateCollisionShapes(recursive: false)
            floor.components.set(InputTargetComponent())
            content.add(floor)
            self.floorEntity = floor

            // 2. Hindernisse erstellen (Wände & Säulen)
            let stoneMaterial = SimpleMaterial(
                color: .init(white: 0.25, alpha: 1.0),
                roughness: 0.85,
                isMetallic: false
            )

            // Rückwand
            let backWall = createObstacle(
                size: [10, 3.5, 0.4],
                position: [0, 1.75, -4],
                material: stoneMaterial
            )
            content.add(backWall)

            // Säule mitten im Raum
            let pillar = createObstacle(
                size: [0.8, 3.5, 0.8],
                position: [-1.5, 1.75, -1.0],
                material: stoneMaterial
            )
            content.add(pillar)

            // 3. Vampir
            let vampire = createVampireCharacter()
            vampire.position = [0, 0, 1]
            content.add(vampire)
            self.vampireEntity = vampire

            // Mondlicht & Kamera
            let moonLight = DirectionalLight()
            moonLight.light.color = .init(
                red: 0.5,
                green: 0.65,
                blue: 1.0,
                alpha: 1.0
            )
            moonLight.light.intensity = 800
            moonLight.shadow = DirectionalLightComponent.Shadow()
            moonLight.look(at: [0, 0.5, 0], from: [-3, 5, 4], relativeTo: nil)
            content.add(moonLight)

            let camera = PerspectiveCamera()
            camera.camera.fieldOfViewInDegrees = 50
            camera.look(
                at: [0, 0.8, -1],
                from: [0, 3.2, 5.5],
                relativeTo: nil
            )
            content.add(camera)
        }
        .gesture(
            SpatialTapGesture()
                .targetedToAnyEntity()
                .onEnded { value in
                    guard value.entity == floorEntity,
                        let vampire = vampireEntity
                    else { return }
                    guard
                        let tapPosition = value.unproject(
                            \.location,
                            to: .scene
                        )
                    else { return }
                    let desiredTarget = SIMD3<Float>(
                        tapPosition.x,
                        vampire.position.y,
                        tapPosition.z
                    )

                    moveVampireSafely(vampire, toward: desiredTarget)
                }
        )
        .background(Color(red: 0.03, green: 0.03, blue: 0.06))
        .ignoresSafeArea()
    }

    // Hilfsfunktion: Erstellt ein solides Hindernis mit Kollisionsbox
    private func createObstacle(
        size: SIMD3<Float>,
        position: SIMD3<Float>,
        material: SimpleMaterial
    ) -> ModelEntity {
        let entity = ModelEntity(
            mesh: .generateBox(size: size),
            materials: [material]
        )
        entity.position = position
        entity.name = "Obstacle"  // Hilft beim Erkennen von Hindernissen
        entity.generateCollisionShapes(recursive: false)  // Wichtig, damit der Raycast es trifft!
        return entity
    }

    // Prüft den Weg per Raycast und stoppt vor Hindernissen
    private func moveVampireSafely(
        _ vampire: Entity,
        toward desiredTarget: SIMD3<Float>
    ) {
        guard let scene = vampire.scene else { return }

        // Strahl auf Hüfthöhe (Y = 0.6) vom Vampir zum Zielpunkt schießen
        let start = vampire.position + SIMD3<Float>(0, 0.6, 0)
        let end = desiredTarget + SIMD3<Float>(0, 0.6, 0)
        let direction = end - start
        let totalDistance = simd_length(direction)
        guard totalDistance > 0.05 else { return }

        let normalizedDir = direction / totalDistance
        let hits = scene.raycast(
            origin: start,
            direction: normalizedDir,
            length: totalDistance,
            query: .nearest
        )

        var finalDestination = desiredTarget

        // Wenn ein Hindernis im Weg steht: 0.45m (Körperradius) davor stoppen
        if let hit = hits.first, hit.entity.name == "Obstacle" {
            let safeDistance = max(hit.distance - 0.45, 0)
            let stopPoint = vampire.position + normalizedDir * safeDistance
            finalDestination = SIMD3<Float>(
                stopPoint.x,
                vampire.position.y,
                stopPoint.z
            )
        }

        // Bewegung ausführen
        let moveDistance = simd_distance(vampire.position, finalDestination)
        guard moveDistance > 0.05 else { return }

        let duration = TimeInterval(moveDistance / 2.5)
        vampire.look(
            at: finalDestination,
            from: vampire.position,
            relativeTo: nil
        )
        vampire.orientation *= simd_quatf(angle: .pi, axis: [0, 1, 0])

        var targetTransform = vampire.transform
        targetTransform.translation = finalDestination
        vampire.move(
            to: targetTransform,
            relativeTo: nil,
            duration: duration,
            timingFunction: .easeInOut
        )
    }
}
