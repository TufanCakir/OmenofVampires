//
//  OmenIconDesign.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import SwiftUI

struct OmenIconDesign: Decodable {
    struct RGB: Decodable {
        let red: Double
        let green: Double
        let blue: Double

        var color: Color { Color(red: red, green: green, blue: blue) }
    }

    struct Point: Decodable {
        let x: CGFloat
        let y: CGFloat

        init(from decoder: Decoder) throws {
            var coordinates = try decoder.unkeyedContainer()
            x = try coordinates.decode(CGFloat.self)
            y = try coordinates.decode(CGFloat.self)
        }
    }

    let background: RGB
    let accent: RGB
    let highlight: RGB
    let midpoint: RGB
    let letterO: [Point]
    let holeO: [Point]
    let letterV: [Point]
    let dots: [Point]
    let dotRadiusX: CGFloat
    let dotRadiusY: CGFloat

    static let bundled = Bundle.main.url(
        forResource: "icon",
        withExtension: "json"
    ).flatMap {
        try? load(from: $0)
    }

    static var defaultAccent: Color {
        bundled?.accent.color ?? Color(red: 0.79, green: 0.20, blue: 0.33)
    }
    static var defaultBackground: Color {
        bundled?.background.color
            ?? Color(red: 0.079, green: 0.044, blue: 0.095)
    }

    static func load(from url: URL) throws -> Self {
        try JSONDecoder().decode(Self.self, from: Data(contentsOf: url))
    }
}
