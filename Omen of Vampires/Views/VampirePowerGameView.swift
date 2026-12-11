//
//  VampirePowerGameView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import SwiftUI

struct VampirePowerGameView: View {
    // Steuert, ob die Vampirkraft gerade aktiv ist
    @State private var isVampireSightActive = false

    // Referenzen auf Szene-Elemente, die wir verändern wollen
    @State private var vampireEntity: Entity?
    @State private var auraLight: PointLight?
    @State private var secretClueEntity: ModelEntity?
    @State private var shadowParticles: ParticleEmitterComponent?

    var body: some View {
        ZStack(alignment: .bottom) {
            RealityView { content in
                content.camera = .virtual

                // Boden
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
                content.add(floor)

                // 1. Deinen Vampir erstellen & merken
                let vampire = createVampireCharacter()
                vampire.position = [0, 0, 0]
                content.add(vampire)
                self.vampireEntity = vampire

                // 2. Aura-Licht direkt am Vampir befestigen (anfangs aus!)
                let powerLight = PointLight()
                powerLight.light.color = .init(
                    red: 0.85,
                    green: 0.05,
                    blue: 0.35,
                    alpha: 1.0
                )  // Mystisches Purpur
                powerLight.light.intensity = 0  // Startet ausgeschaltet
                powerLight.light.attenuationRadius = 6.0
                powerLight.position = [0, 1.2, 0.3]
                vampire.addChild(powerLight)
                self.auraLight = powerLight

                // 3. Schatten-Partikel an den Vampir hängen
                var emitter = ParticleEmitterComponent()
                emitter.emitterShape = .sphere
                emitter.emitterShapeSize = [0.4, 0.8, 0.4]
                emitter.birthLocation = .volume
                emitter.mainEmitter.birthRate = 0  // Startet ausgeschaltet
                emitter.mainEmitter.lifeSpan = 1.2
                emitter.mainEmitter.size = 0.04
                emitter.mainEmitter.color = .constant(
                    .single(.init(red: 0.7, green: 0.0, blue: 0.3, alpha: 0.8))
                )
                emitter.mainEmitter.acceleration = [0, 0.4, 0]  // Steigt langsam wie dunkler Nebel auf
                vampire.components.set(emitter)

                // 4. Geheimer Story-Hinweis (anfangs unsichtbar)
                let clue = ModelEntity(
                    mesh: .generateBox(
                        size: [0.3, 0.3, 0.3],
                        cornerRadius: 0.05
                    ),
                    materials: [
                        UnlitMaterial(
                            color: .init(
                                red: 1.0,
                                green: 0.1,
                                blue: 0.2,
                                alpha: 1.0
                            )
                        )
                    ]
                )
                clue.position = [1.3, 0.2, 0.5]
                clue.isEnabled = false  // Nur mit Vampirkraft sichtbar!
                content.add(clue)
                self.secretClueEntity = clue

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
                moonLight.look(
                    at: [0, 0.5, 0],
                    from: [-3, 5, 4],
                    relativeTo: nil
                )
                content.add(moonLight)

                let camera = PerspectiveCamera()
                camera.camera.fieldOfViewInDegrees = 50
                camera.look(
                    at: [0, 0.9, 0],
                    from: [0, 1.3, 3.2],
                    relativeTo: nil
                )
                content.add(camera)

            } update: { content in
                // Wird automatisch ausgeführt, sobald sich `isVampireSightActive` ändert!
                if isVampireSightActive {

                    // Mystisches Licht geht an
                    auraLight?.light.intensity = 2500
                    // Geheimer Hinweis erscheint
                    secretClueEntity?.isEnabled = true

                    // Partikel aktivieren
                    if var emitter = vampireEntity?.components[
                        ParticleEmitterComponent.self
                    ] {
                        emitter.mainEmitter.birthRate = 45
                        vampireEntity?.components.set(emitter)
                    }

                    // Vampir schwebt leicht nach oben
                    if let vampire = vampireEntity {
                        var floatTransform = vampire.transform
                        floatTransform.translation.y = 0.25
                        vampire.move(
                            to: floatTransform,
                            relativeTo: nil,
                            duration: 0.4
                        )
                    }
                } else {

                    auraLight?.light.intensity = 0
                    secretClueEntity?.isEnabled = false

                    if var emitter = vampireEntity?.components[
                        ParticleEmitterComponent.self
                    ] {
                        emitter.mainEmitter.birthRate = 0
                        vampireEntity?.components.set(emitter)
                    }

                    if let vampire = vampireEntity {
                        var groundTransform = vampire.transform
                        groundTransform.translation.y = 0.0
                        vampire.move(
                            to: groundTransform,
                            relativeTo: nil,
                            duration: 0.4
                        )
                    }
                }
            }
            .background(
                isVampireSightActive
                    ? Color(red: 0.14, green: 0.01, blue: 0.05)
                    : Color(red: 0.03, green: 0.03, blue: 0.06)
            )
            .ignoresSafeArea()

            // SwiftUI-Button am unteren Bildschirmrand
            Button {
                isVampireSightActive.toggle()
            } label: {
                Label(
                    isVampireSightActive
                        ? "Vampirsicht beenden" : "Vampirsicht aktivieren",
                    systemImage: isVampireSightActive ? "eye.fill" : "eye"
                )
                .font(.headline)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    isVampireSightActive
                        ? Color.red.opacity(0.85) : Color.black.opacity(0.75)
                )
                .foregroundStyle(.white)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(Color.red.opacity(0.6), lineWidth: 1.5)
                )
            }
            .padding(.bottom, 30)
        }
    }
}
