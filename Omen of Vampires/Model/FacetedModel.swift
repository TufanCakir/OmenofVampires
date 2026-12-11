//
//  FacetedModel.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import RealityKit
import UIKit

func vampireMaterial(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat)
    -> SimpleMaterial
{
    SimpleMaterial(
        color: UIColor(red: red, green: green, blue: blue, alpha: 1),
        roughness: 0.86,
        isMetallic: false
    )
}

@MainActor
func addBox(
    to parent: Entity,
    size: SIMD3<Float>,
    at position: SIMD3<Float>,
    material: any Material,
    tilt: Float = 0
) {
    let detail = ModelEntity(
        mesh: .generateBox(size: size),
        materials: [material]
    )
    detail.position = position
    detail.orientation = simd_quatf(angle: tilt, axis: [0, 0, 1])
    parent.addChild(detail)
}

typealias FacetedRing = (
    x: Float, y: Float, z: Float, widthRadius: Float, depthRadius: Float
)

@MainActor
func addFacetedVolume(
    to parent: Entity,
    material: SimpleMaterial,
    rings: [FacetedRing]
) {
    let sides = 8
    var vertices: [SIMD3<Float>] = []
    for ring in rings {
        // Each ring defines its center and its horizontal and depth radii.
        for side in 0..<sides {
            let angle = Float(side) * 2 * .pi / Float(sides) + .pi / 8
            vertices.append([
                ring.x + cos(angle) * ring.widthRadius, ring.y,
                ring.z + sin(angle) * ring.depthRadius,
            ])
        }
    }

    var triangles: [Int] = []
    let lastRing = (rings.count - 1) * sides
    for ringStart in stride(from: 0, to: lastRing, by: sides) {
        for side in 0..<sides {
            let current = ringStart + side
            let next = ringStart + (side + 1) % sides
            triangles += [
                current, current + sides, next, next, current + sides,
                next + sides,
            ]
        }
    }
    for side in 1..<(sides - 1) {
        triangles += [
            0, side, side + 1, lastRing, lastRing + side + 1, lastRing + side,
        ]
    }
    addSurface(
        to: parent,
        vertices: vertices,
        triangles: triangles,
        material: material
    )
}

@MainActor
func addSurface(
    to parent: Entity,
    vertices: [SIMD3<Float>],
    triangles: [Int],
    material: SimpleMaterial,
    reverseMaterial: SimpleMaterial? = nil
) {
    var positions: [SIMD3<Float>] = []
    var normals: [SIMD3<Float>] = []
    var materialIndices: [UInt32] = []

    for index in stride(from: 0, to: triangles.count, by: 3) {
        let a = vertices[triangles[index]]
        let b = vertices[triangles[index + 1]]
        let c = vertices[triangles[index + 2]]
        let normal = simd_normalize(simd_cross(b - a, c - a))
        // Separate vertices keep the lighting flat across each triangle.
        positions += [a, b, c]
        normals += [normal, normal, normal]
        materialIndices.append(0)

        if reverseMaterial != nil {
            positions += [a, c, b]
            normals += [-normal, -normal, -normal]
            materialIndices.append(1)
        }
    }

    var descriptor = MeshDescriptor()
    descriptor.positions = MeshBuffers.Positions(positions)
    descriptor.normals = MeshBuffers.Normals(normals)
    descriptor.primitives = .triangles(positions.indices.map { UInt32($0) })
    descriptor.materials = .perFace(materialIndices)

    do {
        let mesh = try MeshResource.generate(from: [descriptor])
        let materials = [material] + [reverseMaterial].compactMap { $0 }
        parent.addChild(ModelEntity(mesh: mesh, materials: materials))
    } catch {
        assertionFailure("Could not generate character mesh: \(error)")
    }
}
