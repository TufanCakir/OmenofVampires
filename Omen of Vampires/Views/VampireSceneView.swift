//
//  VampireSceneView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import SwiftUI

struct VampireSceneView: View {
    var body: some View {
        RealityView { content in
            // 1. Nicht-AR-Modus aktivieren (wichtig für klassische 3D-Games!)
            content.camera = .virtual

            // 3. Boden erstellen, damit Licht & Schatten sichtbar werden
            let floorMesh = MeshResource.generatePlane(width: 20, depth: 20)
            let floorMaterial = SimpleMaterial(
                color: .init(white: 0.12, alpha: 1.0),
                roughness: 0.9,
                isMetallic: false
            )
            let floor = ModelEntity(mesh: floorMesh, materials: [floorMaterial])
            content.add(floor)

            // 4. Deinen Vampir hinzufügen
            let vampire = createVampireCharacter()
            vampire.position = [0, 0, 0]
            content.add(vampire)

            // 5. Kaltes Mondlicht von oben/schräg (DirectionalLight)
            let moonLight = DirectionalLight()
            moonLight.light.color = .init(
                red: 0.5,
                green: 0.65,
                blue: 1.0,
                alpha: 1.0
            )  // Kühles Blau
            moonLight.light.intensity = 800
            moonLight.shadow = DirectionalLightComponent.Shadow()  // Wirft echte Schatten!
            // Licht schräg nach unten auf den Vampir richten
            moonLight.look(at: [0, 0.5, 0], from: [-3, 5, 4], relativeTo: nil)
            content.add(moonLight)

            // 6. Rotes Akzentlicht für Mystik (PointLight, z. B. wie eine Fackel oder Vampirkraft)
            let accentLight = PointLight()
            accentLight.light.color = .init(
                red: 0.9,
                green: 0.1,
                blue: 0.15,
                alpha: 1.0
            )
            accentLight.light.intensity = 400
            accentLight.light.attenuationRadius = 4.0  // Reichweite des Lichts in Metern
            accentLight.position = [1.2, 1.0, -0.8]  // Leicht hinter dem Charakter (Rim-Light)
            content.add(accentLight)

            // 7. Eigene Kamera positionieren
            let camera = PerspectiveCamera()
            camera.camera.fieldOfViewInDegrees = 50  // Etwas enger für filmischen Story-Look
            camera.look(at: [0, 0.9, 0], from: [0, 1.3, 3.2], relativeTo: nil)
            content.add(camera)
        }
        .background(Color(red: 0.03, green: 0.03, blue: 0.06))
    }
}
