//
//  VampireFollowCamView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import Combine
import RealityKit
import SwiftUI

struct VampireFollowCamView: View {
    @State private var vampireEntity: Entity?
    @State private var floorEntity: ModelEntity?
    @State private var cameraEntity: PerspectiveCamera?

    // Speichert das Frame-Update-Abo, damit es aktiv bleibt
    @State private var updateSubscription: EventSubscription?

    // Fester Abstand der Kamera zum Vampir (X: seitlich, Y: Höhe, Z: Entfernung nach hinten)
    private let cameraOffset = SIMD3<Float>(0, 2.8, 5.0)

    var body: some View {
        RealityView { content in
            content.camera = .virtual

            // 1. Größerer Boden (z. B. 40x40 Meter für größere Räume)
            let floor = ModelEntity(
                mesh: .generatePlane(width: 40, depth: 40),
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

            // 2. Vampir platzieren
            let vampire = createVampireCharacter()
            vampire.position = [0, 0, 0]
            content.add(vampire)
            self.vampireEntity = vampire

            // 3. Kamera erstellen & merken
            let camera = PerspectiveCamera()
            camera.camera.fieldOfViewInDegrees = 50
            camera.position = vampire.position + cameraOffset
            camera.look(
                at: vampire.position + [0, 0.8, 0],
                from: camera.position,
                relativeTo: nil
            )
            content.add(camera)
            self.cameraEntity = camera

            // Mondlicht
            let moonLight = DirectionalLight()
            moonLight.light.color = .init(
                red: 0.5,
                green: 0.65,
                blue: 1.0,
                alpha: 1.0
            )
            moonLight.light.intensity = 800
            moonLight.look(at: [0, 0.5, 0], from: [-3, 5, 4], relativeTo: nil)
            content.add(moonLight)

            // 4. Jeden Frame die Kamera sanft nachführen
            self.updateSubscription = content.subscribe(
                to: SceneEvents.Update.self
            ) { event in
                let dt = Float(event.deltaTime)

                // Zielposition für die Kamera = aktuelle Position des Vampirs + Offset
                let desiredCameraPos = vampire.position + cameraOffset

                // Weiche Interpolation (Lerp): Je höher der Faktor (z. B. 5.0), desto direkter folgt sie
                let smoothFactor = min(dt * 5.0, 1.0)
                camera.position = simd_mix(
                    camera.position,
                    desiredCameraPos,
                    SIMD3<Float>(repeating: smoothFactor)
                )

                // Blickrichtung leicht auf Oberkörperhöhe des Vampirs halten
                let lookTarget = vampire.position + SIMD3<Float>(0, 0.8, 0)
                camera.look(
                    at: lookTarget,
                    from: camera.position,
                    relativeTo: nil
                )
            }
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
                    let destination = SIMD3<Float>(
                        tapPosition.x,
                        vampire.position.y,
                        tapPosition.z
                    )
                    moveVampire(vampire, to: destination)
                }
        )
        .background(Color(red: 0.03, green: 0.03, blue: 0.06))
        .ignoresSafeArea()
    }

    private func moveVampire(_ vampire: Entity, to destination: SIMD3<Float>) {
        let distance = simd_distance(vampire.position, destination)
        let duration = TimeInterval(max(distance / 2.5, 0.1))

        vampire.look(at: destination, from: vampire.position, relativeTo: nil)
        vampire.orientation *= simd_quatf(angle: .pi, axis: [0, 1, 0])

        var targetTransform = vampire.transform
        targetTransform.translation = destination
        vampire.move(
            to: targetTransform,
            relativeTo: nil,
            duration: duration,
            timingFunction: .easeInOut
        )
    }
}
