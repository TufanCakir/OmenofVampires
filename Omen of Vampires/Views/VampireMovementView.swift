//
//  VampireMovementView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import SwiftUI

struct VampireMovementView: View {
    @State private var vampireEntity: Entity?
    @State private var floorEntity: ModelEntity?
    @State private var targetMarker: ModelEntity?

    var body: some View {
        RealityView { content in
            content.camera = .virtual

            // 1. Boden erstellen & für Touch-Taps vorbereiten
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
            floor.generateCollisionShapes(recursive: false)  // Pflicht für Treffer-Erkennung
            floor.components.set(InputTargetComponent())  // Macht den Boden antippbar
            content.add(floor)
            self.floorEntity = floor

            // 2. Kleiner Ziel-Indikator auf dem Boden (zeigt an, wohin man getippt hat)
            let marker = ModelEntity(
                mesh: .generateCylinder(height: 0.01, radius: 0.25),
                materials: [
                    UnlitMaterial(
                        color: .init(
                            red: 0.8,
                            green: 0.1,
                            blue: 0.2,
                            alpha: 0.7
                        )
                    )
                ]
            )
            marker.isEnabled = false
            content.add(marker)
            self.targetMarker = marker

            // 3. Vampir hinzufügen
            let vampire = createVampireCharacter()
            vampire.position = [0, 0, 0]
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
            moonLight.look(at: [0, 0.5, 0], from: [-3, 5, 4], relativeTo: nil)
            content.add(moonLight)

            let camera = PerspectiveCamera()
            camera.camera.fieldOfViewInDegrees = 50
            camera.look(at: [0, 0.8, 0], from: [0, 2.5, 4.5], relativeTo: nil)
            content.add(camera)
        }
        // 4. Touch-Geste für den Boden auswerten
        .gesture(
            SpatialTapGesture()
                .targetedToAnyEntity()
                .onEnded { value in
                    // Prüfen, ob auf den Boden getippt wurde
                    guard value.entity == floorEntity,
                        let vampire = vampireEntity
                    else { return }

                    // 3D-Trefferpunkt auf dem Boden berechnen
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

    // Bewegt & dreht den Vampir flüssig zum Zielpunkt
    private func moveVampire(_ vampire: Entity, to destination: SIMD3<Float>) {
        // Zielkreis kurz auf dem Boden anzeigen
        if let marker = targetMarker {
            marker.position = [destination.x, 0.01, destination.z]
            marker.isEnabled = true
        }

        // Entfernung berechnen, damit die Geschwindigkeit immer gleich bleibt (z. B. 2.5 Meter/Sekunde)
        let distance = simd_distance(vampire.position, destination)
        let speed: Float = 2.5
        let duration = TimeInterval(max(distance / speed, 0.1))

        // Blickrichtung des Vampirs zum Ziel drehen
        vampire.look(at: destination, from: vampire.position, relativeTo: nil)
        // Hinweis: look(at:) richtet die -Z-Achse aus – falls dein Vampir nach +Z schaut, drehen wir ihn um 180°:
        vampire.orientation *= simd_quatf(angle: .pi, axis: [0, 1, 0])

        // Ziel-Transform setzen und losgleiten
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
