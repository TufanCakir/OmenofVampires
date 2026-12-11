//
//  GameLevel.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import Foundation
import SwiftUI
import UIKit

struct GameLevel: Decodable, Identifiable {
    enum Layout: String, Decodable {
        case crypt
        case courtyard
        case ruins
    }

    struct Point: Decodable {
        let x: Float
        let z: Float

        var position: SIMD3<Float> { [x, 0, z] }
    }

    struct Patrol: Decodable {
        let center: Point
        let radius: Point
        let angle: Float
        let speed: Float
        let armor: String
        let modelAsset: String?
    }

    struct Theme: Decodable {
        let stone: String
        let skyTop: String
        let skyHorizon: String
        let skyBottom: String
        let moonlight: String
        let flame: String
        let fog: String
        let relic: String
        let cloak: String
        let skyboxAsset: String?
    }

    let id: String
    let order: Int
    let title: String
    let layout: Layout
    let width: Float
    let depth: Float
    let entrance: Point
    let relics: [Point]
    let fog: [Point]
    let patrols: [Patrol]
    let theme: Theme
    let vampireModelAsset: String?
    let creditReward: Int?

    static func load(from bundle: Bundle = .main) throws -> [GameLevel] {
        let urls =
            bundle.urls(forResourcesWithExtension: "json", subdirectory: nil)
            ?? []
        let decoder = JSONDecoder()
        let levels = try urls.filter {
            $0.lastPathComponent.hasPrefix("level-")
        }.map { url in
            try decoder.decode(GameLevel.self, from: Data(contentsOf: url))
        }
        guard !levels.isEmpty, Set(levels.map(\.id)).count == levels.count,
            levels.allSatisfy(\.isPlayable)
        else {
            throw CocoaError(.fileReadCorruptFile)
        }
        return levels.sorted { ($0.order, $0.id) < ($1.order, $1.id) }
    }

    private var isPlayable: Bool {
        guard width >= 2, depth >= 2, !relics.isEmpty,
            (0...1000).contains(creditReward ?? 80)
        else { return false }
        let points = [entrance] + relics + fog
        return points.allSatisfy {
            abs($0.x) <= width / 2 - 0.35 && abs($0.z) <= depth / 2 - 0.35
        }
            && patrols.allSatisfy {
                $0.radius.x > 0 && $0.radius.z > 0 && $0.speed > 0
                    && abs($0.center.x) + $0.radius.x <= width / 2
                    && abs($0.center.z) + $0.radius.z <= depth / 2
            }
    }
}

extension UIColor {
    convenience init(gameHex hex: String) {
        let rgb = UInt32(hex, radix: 16) ?? 0x888888
        self.init(
            red: CGFloat((rgb >> 16) & 255) / 255,
            green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255,
            alpha: 1
        )
    }

    func shaded(by factor: CGFloat) -> UIColor {
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        getRed(&red, green: &green, blue: &blue, alpha: nil)
        return UIColor(
            red: min(red * factor, 1),
            green: min(green * factor, 1),
            blue: min(blue * factor, 1),
            alpha: 1
        )
    }
}
