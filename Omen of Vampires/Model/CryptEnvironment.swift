//
//  CryptEnvironment.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import UIKit

@MainActor
enum CryptEnvironment {
    private static let fogRadius: Float = 0.82

    static func make(for level: GameLevel) -> Entity {
        let width = level.width
        let depth = level.depth
        let room = Entity()
        let stoneColor = UIColor(gameHex: level.theme.stone)
        let foundation = stone(stoneColor, shade: 0.5)
        let wall = stone(stoneColor, shade: 0.78)
        let trim = stone(stoneColor, shade: 1.17)
        let tileMaterials = [0.89, 1, 1.12, 0.96].map {
            stone(stoneColor, shade: $0)
        }
        let flameColor = UIColor(gameHex: level.theme.flame)
        let ember = UnlitMaterial(color: flameColor)

        let floor = ModelEntity(
            mesh: .generatePlane(width: width, depth: depth),
            materials: [foundation]
        )
        floor.name = "CryptFloor"
        floor.generateCollisionShapes(recursive: false)
        floor.components.set(InputTargetComponent())
        room.addChild(floor)

        let columns = 8
        let rows = 10
        let tileWidth = width / Float(columns)
        let tileDepth = depth / Float(rows)
        let tileMesh = MeshResource.generateBox(
            size: [tileWidth - 0.026, 0.055, tileDepth - 0.026],
            cornerRadius: 0.022
        )
        for row in 0..<rows {
            for column in 0..<columns {
                let material = tileMaterials[
                    (row * 7 + column * 13 + row * column) % tileMaterials.count
                ]
                let tile = ModelEntity(mesh: tileMesh, materials: [material])
                tile.position = [
                    (Float(column) + 0.5) * tileWidth - width / 2,
                    -0.02,
                    (Float(row) + 0.5) * tileDepth - depth / 2,
                ]
                room.addChild(tile)
            }
        }

        for side: Float in [-1, 1] {
            let x = side * width / 2
            box(
                in: room,
                size: [0.26, 0.62, depth],
                at: [x, 0.30, 0],
                material: wall
            )
            box(
                in: room,
                size: [0.36, 0.10, depth],
                at: [x, 0.64, 0],
                material: trim
            )
            let back = -depth / 2
            switch level.layout {
            case .crypt:
                let span = width / 2 - 0.82
                box(
                    in: room,
                    size: [span, 1.6, 0.30],
                    at: [side * (0.82 + span / 2), 0.8, back],
                    material: wall
                )
                box(
                    in: room,
                    size: [0.30, 1.36, 0.44],
                    at: [side * 0.88, 0.68, back],
                    material: trim
                )
            case .courtyard, .ruins:
                for column in 0..<3 {
                    let x = side * (0.6 + Float(column) * (width / 2 - 0.6) / 3)
                    let heights: [Float] =
                        level.layout == .ruins
                        ? [0.7, 1.85, 1.1] : [1.35, 2.2, 1.35]
                    let height = heights[column]
                    box(
                        in: room,
                        size: [0.52, height, 0.65],
                        at: [x, height / 2, back],
                        material: wall
                    )
                    box(
                        in: room,
                        size: [0.64, 0.12, 0.75],
                        at: [x, height, back],
                        material: trim
                    )
                    if level.layout == .ruins {
                        let thorn = ModelEntity(
                            mesh: .generateCone(height: 0.62, radius: 0.2),
                            materials: [trim]
                        )
                        thorn.position = [x, height + 0.37, back]
                        thorn.orientation = simd_quatf(
                            angle: side * 0.22,
                            axis: [0, 0, 1]
                        )
                        room.addChild(thorn)
                    }
                }
            }

            for z: Float in [-2.7, 0.8] {
                box(
                    in: room,
                    size: [0.57, 0.16, 0.57],
                    at: [x, 0.08, z],
                    material: trim
                )
                box(
                    in: room,
                    size: [0.35, 1.45, 0.35],
                    at: [x, 0.75, z],
                    material: wall
                )
                box(
                    in: room,
                    size: [0.50, 0.16, 0.50],
                    at: [x, 1.48, z],
                    material: trim
                )
            }

            let torchPosition = SIMD3<Float>(
                side * (width / 2 - 0.23),
                1.65,
                -2.7
            )
            let flame = ModelEntity(
                mesh: .generateCone(height: 0.26, radius: 0.085),
                materials: [ember]
            )
            flame.position = torchPosition
            room.addChild(flame)

            let torch = PointLight()
            torch.light.color = flameColor
            torch.light.intensity = 360
            torch.light.attenuationRadius = 3.5
            torch.position = torchPosition
            room.addChild(torch)
        }

        if level.layout != .crypt {
            box(
                in: room,
                size: [width, 0.21, 0.75],
                at: [0, 0.10, -depth / 2],
                material: wall
            )
        } else {
            // Separate masonry blocks trace the curve over the rear opening.
            for index in 0...8 {
                let angle = Float(index) * .pi / 8
                let block = ModelEntity(
                    mesh: .generateBox(size: [0.30, 0.35, 0.48]),
                    materials: [trim]
                )
                block.position = [
                    cos(angle) * 0.88, 1.35 + sin(angle) * 0.88, -depth / 2,
                ]
                block.orientation = simd_quatf(angle: angle, axis: [0, 0, 1])
                room.addChild(block)
            }
        }

        if level.theme.skyboxAsset == nil {
            let moon = ModelEntity(
                mesh: .generateSphere(
                    radius: level.layout == .crypt ? 0.57 : 0.82
                ),
                materials: [
                    UnlitMaterial(
                        color: UIColor(gameHex: level.theme.moonlight)
                    )
                ]
            )
            moon.position = [
                level.layout == .crypt ? -3.1 : 3.1, 1.65, -depth / 2 - 4.2,
            ]
            room.addChild(moon)
        }

        let smokeImage = makeSmokeImage()
        let fogColor = UIColor(gameHex: level.theme.fog)
        for center in level.fog {
            room.addChild(
                makeFog(at: center.position, color: fogColor, image: smokeImage)
            )
        }
        return room
    }

    static func conceals(_ position: SIMD3<Float>, in level: GameLevel) -> Bool
    {
        level.fog.contains { center in
            simd_distance(
                SIMD2(position.x, position.z),
                SIMD2(center.x, center.z)
            ) <= fogRadius
        }
    }

    private static func makeFog(
        at center: SIMD3<Float>,
        color: UIColor,
        image: TextureResource?
    ) -> Entity {
        let fog = Entity()
        fog.position = center

        var emitter = ParticleEmitterComponent()
        emitter.emitterShape = .box
        emitter.emitterShapeSize = [fogRadius * 1.35, 0.13, fogRadius * 1.35]
        emitter.birthLocation = .volume
        emitter.speed = 0.075
        emitter.mainEmitter.image = image
        emitter.mainEmitter.birthRate = 14
        emitter.mainEmitter.lifeSpan = 4
        emitter.mainEmitter.size = 0.31
        emitter.mainEmitter.sizeVariation = 0.10
        emitter.mainEmitter.angularSpeedVariation = 0.22
        emitter.mainEmitter.color = .evolving(
            start: .single(color.withAlphaComponent(0.31)),
            end: .single(color.withAlphaComponent(0))
        )
        let smoke = Entity()
        smoke.position.y = 0.34
        smoke.components.set(emitter)
        fog.addChild(smoke)

        var marker = UnlitMaterial(color: color)
        marker.blending = .transparent(opacity: 0.19)
        let ground = ModelEntity(
            mesh: .generateCylinder(height: 0.007, radius: fogRadius),
            materials: [marker]
        )
        ground.position.y = 0.015
        fog.addChild(ground)
        return fog
    }

    private static func makeSmokeImage() -> TextureResource? {
        let size = CGSize(width: 64, height: 64)
        let image = UIGraphicsImageRenderer(size: size).image { context in
            let colors = [
                UIColor.white.cgColor,
                UIColor.white.withAlphaComponent(0.35).cgColor,
                UIColor.white.withAlphaComponent(0).cgColor,
            ]
            guard
                let gradient = CGGradient(
                    colorsSpace: CGColorSpaceCreateDeviceRGB(),
                    colors: colors as CFArray,
                    locations: [0, 0.46, 1]
                )
            else { return }
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            context.cgContext.drawRadialGradient(
                gradient,
                startCenter: center,
                startRadius: 2,
                endCenter: center,
                endRadius: size.width / 2,
                options: [.drawsBeforeStartLocation]
            )
        }
        guard let cgImage = image.cgImage else { return nil }
        return try? TextureResource(
            image: cgImage,
            options: .init(semantic: .color)
        )
    }

    private static func stone(_ color: UIColor, shade: CGFloat)
        -> SimpleMaterial
    {
        SimpleMaterial(
            color: color.shaded(by: shade),
            roughness: 0.96,
            isMetallic: false
        )
    }

    private static func box(
        in parent: Entity,
        size: SIMD3<Float>,
        at position: SIMD3<Float>,
        material: SimpleMaterial
    ) {
        let box = ModelEntity(
            mesh: .generateBox(size: size),
            materials: [material]
        )
        box.position = position
        parent.addChild(box)
    }
}
