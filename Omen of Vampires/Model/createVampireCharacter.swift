//
//  createVampireCharacter.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import UIKit

@MainActor
func createVampireCharacter(
    cloakColor: UIColor? = nil,
    character: VampireCharacter = .classic
) -> Entity {
    let cloakColor = cloakColor ?? UIColor(gameHex: character.cloak)
    let vampire = Entity()
    let torso = Entity()
    torso.name = VampireJoint.torso
    vampire.addChild(torso)
    let coat = vampireMaterial(0.13, 0.10, 0.22)
    let leather = vampireMaterial(0.075, 0.065, 0.115)
    let hair = vampireMaterial(0.12, 0.09, 0.16)
    let skin = vampireMaterial(0.77, 0.69, 0.76)
    let wine = SimpleMaterial(
        color: cloakColor,
        roughness: 0.86,
        isMetallic: false
    )
    let lining = SimpleMaterial(
        color: cloakColor.shaded(by: 0.53),
        roughness: 0.86,
        isMetallic: false
    )
    let brass = vampireMaterial(0.78, 0.55, 0.29)
    let eyes = UnlitMaterial(
        color: UIColor(red: 1, green: 0.19, blue: 0.34, alpha: 1)
    )

    // The vampire faces +Z, with the soles resting at Y = 0.
    addFacetedVolume(
        to: torso,
        material: coat,
        rings: [
            (0, 0.33, -0.035, 0.32, 0.155),
            (-0.025, 0.56, 0, 0.24, 0.15),
            (0, 0.79, 0, 0.17, 0.13),
            (0, 1.07, 0, 0.275, 0.16),
            (0, 1.17, -0.015, 0.24, 0.14),
            (0, 1.22, -0.01, 0.10, 0.095),
        ]
    )

    for (index, side) in ([-1, 1] as [Float]).enumerated() {
        let leg = vampirePivot(
            named: VampireJoint.legs[index],
            at: [side * 0.105, 0.42, 0],
            on: vampire
        )
        let arm = vampirePivot(
            named: VampireJoint.arms[index],
            at: [side * 0.245, 1.15, -0.02],
            on: torso
        )

        addFacetedVolume(
            to: leg,
            material: leather,
            rings: [
                (side * 0.12, 0, 0.055, 0.077, 0.14),
                (side * 0.12, 0.075, 0.055, 0.083, 0.14),
                (side * 0.115, 0.155, 0, 0.064, 0.074),
                (side * 0.105, 0.44, -0.012, 0.078, 0.079),
            ]
        )
        addFacetedVolume(
            to: arm,
            material: coat,
            rings: [
                (side * 0.34, 0.68, 0.025, 0.06, 0.059),
                (side * 0.37, 0.82, -0.025, 0.065, 0.068),
                (side * 0.31, 1.08, -0.025, 0.091, 0.085),
                (side * 0.245, 1.19, -0.02, 0.09, 0.082),
            ]
        )
        addBox(
            to: arm,
            size: [0.075, 0.10, 0.07],
            at: [side * 0.333, 0.637, 0.039],
            material: skin
        )

        let lapel: [SIMD3<Float>] = [
            [side * 0.105, 1.225, 0.08],
            [side * 0.215, 1.12, 0.123],
            [side * 0.135, 0.985, 0.16],
            [side * 0.035, 0.885, 0.132],
            [side * 0.091, 1.06, 0.165],
        ]
        addSurface(
            to: torso,
            vertices: lapel,
            triangles: [0, 1, 4, 1, 2, 4, 2, 3, 4],
            material: wine,
            reverseMaterial: lining
        )

        let collar: [SIMD3<Float>] = [
            [side * 0.125, 1.11, 0.065],
            [side * 0.16, 1.31, -0.055],
            [side * 0.255, 1.52, -0.16],
            [side * 0.26, 1.265, -0.205],
            [side * 0.19, 1.14, -0.14],
        ]
        addSurface(
            to: torso,
            vertices: collar,
            triangles: [0, 1, 4, 1, 2, 3, 1, 3, 4],
            material: wine,
            reverseMaterial: lining
        )
    }

    addBox(
        to: torso,
        size: [0.26, 0.063, 0.045],
        at: [0, 0.79, 0.119],
        material: leather
    )
    addBox(
        to: torso,
        size: [0.07, 0.055, 0.028],
        at: [0, 0.79, 0.15],
        material: brass
    )
    addBox(
        to: torso,
        size: [0.055, 0.06, 0.03],
        at: [0, 1.045, 0.168],
        material: brass
    )

    addFacetedVolume(
        to: torso,
        material: skin,
        rings: [
            (0, 1.16, 0, 0.058, 0.06),
            (0, 1.235, 0.025, 0.06, 0.064),
            (0, 1.28, 0.043, 0.084, 0.09),
            (0, 1.40, 0.012, 0.127, 0.119),
            (0, 1.51, 0.002, 0.117, 0.106),
            (0, 1.565, -0.018, 0.075, 0.074),
        ]
    )
    addFacetedVolume(
        to: torso,
        material: hair,
        rings: [
            (0, 1.365, -0.065, 0.09, 0.061),
            (0, 1.49, -0.026, 0.132, 0.12),
            (-0.017, 1.59, -0.032, 0.11, 0.095),
            (-0.049, 1.645, -0.065, 0.022, 0.027),
        ]
    )

    let fringe: [SIMD3<Float>] = [
        [-0.112, 1.49, 0.067], [-0.075, 1.56, 0.082], [0.077, 1.54, 0.087],
        [0.11, 1.48, 0.071], [0.025, 1.465, 0.123], [-0.02, 1.423, 0.125],
        [-0.059, 1.48, 0.112],
    ]
    addSurface(
        to: torso,
        vertices: fringe,
        triangles: [0, 6, 1, 1, 6, 2, 6, 4, 2, 6, 5, 4, 4, 3, 2],
        material: hair,
        reverseMaterial: hair
    )

    for side: Float in [-1, 1] {
        addBox(
            to: torso,
            size: [0.057, 0.019, 0.014],
            at: [side * 0.052, 1.414, 0.119],
            material: eyes,
            tilt: side * 0.22
        )
        addBox(
            to: torso,
            size: [0.058, 0.015, 0.018],
            at: [side * 0.053, 1.433, 0.117],
            material: hair,
            tilt: side * 0.22
        )
    }
    addBox(
        to: torso,
        size: [0.05, 0.009, 0.012],
        at: [0, 1.327, 0.135],
        material: lining
    )

    // Asymmetric panels and alternating ridges give the cape a curved silhouette and visible folds.
    let cape: [SIMD3<Float>] = [
        [-0.245, 1.17, -0.125], [-0.11, 1.19, -0.177], [0.02, 1.19, -0.165],
        [0.16, 1.18, -0.182], [0.25, 1.16, -0.122],
        [-0.32, 0.91, -0.17], [-0.17, 0.89, -0.255], [0.015, 0.88, -0.211],
        [0.22, 0.91, -0.271], [0.33, 0.97, -0.198],
        [-0.47, 0.52, -0.33], [-0.25, 0.47, -0.402], [0.01, 0.46, -0.31],
        [0.28, 0.52, -0.45], [0.435, 0.64, -0.345],
        [-0.56, 0.23, -0.53], [-0.29, 0.13, -0.55], [0.015, 0.21, -0.455],
        [0.33, 0.30, -0.59], [0.505, 0.46, -0.52],
    ]
    var capeTriangles: [Int] = []
    for row in 0..<3 {
        for column in 0..<4 {
            let top = row * 5 + column
            capeTriangles += [top, top + 5, top + 1, top + 1, top + 5, top + 6]
        }
    }
    let capeMount = vampirePivot(
        named: VampireJoint.cape,
        at: [0, 1.16, -0.15],
        on: torso
    )
    addSurface(
        to: capeMount,
        vertices: cape,
        triangles: capeTriangles,
        material: wine,
        reverseMaterial: lining
    )

    addCharacterDetails(character, to: torso)
    return vampire
}

@MainActor
private func addCharacterDetails(
    _ character: VampireCharacter,
    to torso: Entity
) {
    switch character {
    case .classic:
        return
    case .ash:
        let ember = vampireMaterial(0.82, 0.33, 0.12)
        for side: Float in [-1, 1] {
            addFacetedVolume(
                to: torso,
                material: ember,
                rings: [
                    (side * 0.29, 1.10, 0, 0.10, 0.13),
                    (side * 0.32, 1.20, 0, 0.12, 0.12),
                    (side * 0.40, 1.36, -0.035, 0.015, 0.025),
                ]
            )
        }
    case .frost:
        let ice = vampireMaterial(0.52, 0.76, 0.87)
        addBox(
            to: torso,
            size: [0.19, 0.096, 0.04],
            at: [0, 1.365, 0.139],
            material: ice
        )
        addBox(
            to: torso,
            size: [0.14, 0.066, 0.06],
            at: [0, 1.242, 0.099],
            material: ice
        )
    case .eclipse:
        let metal = vampireMaterial(0.77, 0.54, 0.30)
        addFacetedVolume(
            to: torso,
            material: metal,
            rings: [
                (0, 1.49, -0.04, 0.139, 0.121),
                (0, 1.56, -0.04, 0.142, 0.125),
            ]
        )
        for x: Float in [-0.10, 0, 0.10] {
            addFacetedVolume(
                to: torso,
                material: metal,
                rings: [
                    (x, 1.55, 0.057, 0.032, 0.026),
                    (x * 1.19, x == 0 ? 1.73 : 1.68, 0.065, 0.006, 0.008),
                ]
            )
        }
    }
}

@MainActor
private func vampirePivot(
    named name: String,
    at position: SIMD3<Float>,
    on parent: Entity
) -> Entity {
    let pivot = Entity()
    pivot.name = name
    pivot.position = position
    parent.addChild(pivot)

    // Preserve the model's rest pose while rotating the mesh around its joint.
    let meshRoot = Entity()
    meshRoot.position = -position
    pivot.addChild(meshRoot)
    return meshRoot
}
