//
//  VampireAnimator.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit

enum VampireJoint {
    static let torso = "VampireTorso"
    static let cape = "VampireCape"
    static let arms = ["VampireLeftShoulder", "VampireRightShoulder"]
    static let legs = ["VampireLeftHip", "VampireRightHip"]
}

@MainActor
final class VampireAnimator {
    private let torso: Entity
    private let cape: Entity
    private let arms: [Entity]
    private let legs: [Entity]
    private let legRestHeights: [Float]
    private var lastPosition: SIMD3<Float>
    private var gaitPhase: Float = 0
    private var idlePhase: Float = 0
    private var walkBlend: Float = 0

    init?(vampire: Entity) {
        guard let torso = vampire.findEntity(named: VampireJoint.torso),
            let cape = vampire.findEntity(named: VampireJoint.cape)
        else { return nil }
        let arms = VampireJoint.arms.compactMap {
            vampire.findEntity(named: $0)
        }
        let legs = VampireJoint.legs.compactMap {
            vampire.findEntity(named: $0)
        }
        guard arms.count == 2, legs.count == 2 else { return nil }

        self.torso = torso
        self.cape = cape
        self.arms = arms
        self.legs = legs
        legRestHeights = legs.map { $0.position.y }
        lastPosition = vampire.position
    }

    func update(position: SIMD3<Float>, deltaTime: Float) {
        guard deltaTime > 0 else { return }
        let distance = simd_distance(
            SIMD2(position.x, position.z),
            SIMD2(lastPosition.x, lastPosition.z)
        )
        lastPosition = position

        let speed = min(distance / deltaTime, 2.5)
        let targetBlend = speed / 2.5
        walkBlend += (targetBlend - walkBlend) * min(deltaTime * 14, 1)
        gaitPhase = (gaitPhase + speed * deltaTime * (2 * .pi / 1.0))
            .truncatingRemainder(dividingBy: 2 * .pi)
        idlePhase = (idlePhase + deltaTime * 2.2).truncatingRemainder(
            dividingBy: 2 * .pi
        )
        applyPose()
    }

    func reset(at position: SIMD3<Float>) {
        lastPosition = position
        gaitPhase = 0
        idlePhase = 0
        walkBlend = 0
        applyPose()
    }

    private func applyPose() {
        let breath = sin(idlePhase) * (1 - walkBlend)
        let stride = sin(gaitPhase)
        torso.position.y = breath * 0.012 + abs(stride) * 0.034 * walkBlend

        for index in legs.indices {
            let swing = index == 0 ? stride : -stride
            legs[index].orientation = simd_quatf(
                angle: swing * 0.59 * walkBlend,
                axis: [1, 0, 0]
            )
            legs[index].position.y =
                legRestHeights[index]
                + max(0, index == 0 ? cos(gaitPhase) : -cos(gaitPhase)) * 0.063
                * walkBlend
            arms[index].orientation = simd_quatf(
                angle: -swing * 0.44 * walkBlend + breath * 0.018,
                axis: [1, 0, 0]
            )
        }

        let billow = 0.19 * walkBlend + sin(gaitPhase - 0.8) * 0.07 * walkBlend
        cape.orientation =
            simd_quatf(angle: billow + breath * 0.026, axis: [1, 0, 0])
            * simd_quatf(angle: stride * 0.094 * walkBlend, axis: [0, 0, 1])
    }
}
