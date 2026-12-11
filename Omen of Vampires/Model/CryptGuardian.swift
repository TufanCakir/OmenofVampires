//
//  CryptGuardian.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import UIKit

@MainActor
final class CryptGuardian {
    let entity = Entity()

    private let torso = Entity()
    private let hips = [Entity(), Entity()]
    private let knees = [Entity(), Entity()]
    private let shoulders = [Entity(), Entity()]
    private let center: SIMD3<Float>
    private let radius: SIMD2<Float>
    private let startingAngle: Float
    private let angularSpeed: Float
    private var elapsed: Float = 0
    private let usesCustomModel: Bool

    init(
        center: SIMD3<Float>,
        radius: SIMD2<Float>,
        startingAngle: Float,
        angularSpeed: Float,
        armorColor: UIColor,
        model: Entity?
    ) {
        self.center = center
        self.radius = radius
        self.startingAngle = startingAngle
        self.angularSpeed = angularSpeed
        usesCustomModel = model != nil

        entity.name = "Crypt Guardian"
        if let model {
            entity.addChild(model)
            reset()
            return
        }

        torso.name = "Torso"
        entity.addChild(torso)

        let iron = SimpleMaterial(
            color: armorColor,
            roughness: 0.86,
            isMetallic: false
        )
        let cloth = vampireMaterial(0.13, 0.17, 0.21)
        let bone = vampireMaterial(0.77, 0.70, 0.50)
        let brass = vampireMaterial(0.72, 0.48, 0.22)
        let glow = UnlitMaterial(
            color: UIColor(red: 1, green: 0.68, blue: 0.19, alpha: 1)
        )

        addFacetedVolume(
            to: torso,
            material: iron,
            rings: [
                (0, 0.54, 0, 0.145, 0.085),
                (0, 0.68, 0, 0.15, 0.105),
                (0, 0.90, 0, 0.22, 0.13),
                (0, 1.01, 0, 0.105, 0.09),
            ]
        )
        addFacetedVolume(
            to: torso,
            material: iron,
            rings: [
                (0, 0.99, 0, 0.08, 0.085),
                (0, 1.09, 0, 0.128, 0.115),
                (0, 1.22, -0.02, 0.112, 0.104),
                (0, 1.37, -0.061, 0.017, 0.024),
            ]
        )
        addBox(
            to: torso,
            size: [0.145, 0.085, 0.036],
            at: [0, 1.064, 0.099],
            material: bone
        )
        addBox(
            to: torso,
            size: [0.11, 0.021, 0.03],
            at: [0, 1.125, 0.108],
            material: glow
        )
        addBox(
            to: torso,
            size: [0.11, 0.095, 0.026],
            at: [0, 0.82, 0.119],
            material: brass,
            tilt: .pi / 4
        )

        for index in hips.indices {
            let side: Float = index == 0 ? -1 : 1
            let label = index == 0 ? "Left" : "Right"

            let hip = hips[index]
            hip.name = "\(label) Hip"
            hip.position = [side * 0.102, 0.53, 0]
            entity.addChild(hip)
            addBox(
                to: hip,
                size: [0.13, 0.23, 0.135],
                at: [0, -0.11, 0],
                material: cloth
            )

            let knee = knees[index]
            knee.name = "\(label) Knee"
            knee.position = [0, -0.235, 0]
            hip.addChild(knee)
            addBox(
                to: knee,
                size: [0.11, 0.22, 0.12],
                at: [0, -0.11, 0],
                material: iron
            )
            addBox(
                to: knee,
                size: [0.126, 0.075, 0.205],
                at: [0, -0.245, 0.043],
                material: cloth
            )

            let shoulder = shoulders[index]
            shoulder.name = "\(label) Shoulder"
            shoulder.position = [side * 0.205, 0.92, 0]
            torso.addChild(shoulder)
            addFacetedVolume(
                to: shoulder,
                material: iron,
                rings: [
                    (side * 0.045, -0.13, 0, 0.07, 0.061),
                    (side * 0.07, -0.025, 0, 0.093, 0.084),
                    (side * 0.085, 0.10, -0.023, 0.035, 0.045),
                ]
            )
            addBox(
                to: shoulder,
                size: [0.097, 0.235, 0.105],
                at: [side * 0.049, -0.19, 0],
                material: cloth
            )
            addBox(
                to: shoulder,
                size: [0.108, 0.14, 0.116],
                at: [side * 0.05, -0.28, 0.02],
                material: iron
            )
        }

        reset()
    }

    func reset() {
        elapsed = 0
        update(deltaTime: 0)
    }

    func update(deltaTime: Float) {
        elapsed += deltaTime
        let angle = startingAngle + elapsed * angularSpeed
        entity.position =
            center + [cos(angle) * radius.x, 0, sin(angle) * radius.y]
        let direction: SIMD3<Float> = [
            -sin(angle) * radius.x, 0, cos(angle) * radius.y,
        ]
        entity.orientation = simd_quatf(
            angle: atan2(direction.x, direction.z),
            axis: [0, 1, 0]
        )

        guard !usesCustomModel else { return }
        let phase = elapsed * 6
        torso.position.y = abs(sin(phase)) * 0.03
        for index in hips.indices {
            let stride = sin(phase + Float(index) * .pi)
            hips[index].orientation = simd_quatf(
                angle: stride * 0.39,
                axis: [1, 0, 0]
            )
            knees[index].orientation = simd_quatf(
                angle: max(0, -stride) * 0.48,
                axis: [1, 0, 0]
            )
            shoulders[index].orientation = simd_quatf(
                angle: -stride * 0.29,
                axis: [1, 0, 0]
            )
        }
    }
}
