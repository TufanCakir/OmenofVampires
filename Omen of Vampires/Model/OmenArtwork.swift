//
//  OmenArtwork.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import SwiftUI

enum OmenMotif: String, CaseIterable, Identifiable {
    case monogram = "O:V"
    case bat = "Fledermaus"
    case fangs = "Vampirzähne"

    var id: Self { self }
}

struct OmenMark: View {
    var motif = OmenMotif.monogram
    var accent = Color(red: 0.79, green: 0.20, blue: 0.33)
    var ink = Color(red: 0.075, green: 0.044, blue: 0.085)

    var body: some View {
        Canvas { context, size in
            let side = min(size.width, size.height)
            let origin = CGPoint(
                x: (size.width - side) / 2,
                y: (size.height - side) / 2
            )

            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: origin.x + x * side, y: origin.y + y * side)
            }

            if motif == .monogram {
                drawMonogram(in: context, point: point)
                return
            }

            var moon = Path()
            moon.move(to: point(0.73, 0.12))
            moon.addCurve(
                to: point(0.70, 0.86),
                control1: point(1.02, 0.27),
                control2: point(0.99, 0.73)
            )
            moon.addCurve(
                to: point(0.13, 0.54),
                control1: point(0.43, 0.99),
                control2: point(0.15, 0.82)
            )
            moon.addCurve(
                to: point(0.44, 0.68),
                control1: point(0.21, 0.66),
                control2: point(0.32, 0.71)
            )
            moon.addCurve(
                to: point(0.73, 0.12),
                control1: point(0.74, 0.64),
                control2: point(0.84, 0.34)
            )
            moon.closeSubpath()
            context.fill(
                moon,
                with: .linearGradient(
                    Gradient(colors: [accent, accent.opacity(0.43)]),
                    startPoint: point(0.68, 0.16),
                    endPoint: point(0.42, 0.92)
                )
            )

            let batOutline: [(CGFloat, CGFloat)] = [
                (0.50, 0.38), (0.45, 0.31), (0.43, 0.43), (0.33, 0.40),
                (0.10, 0.26), (0.18, 0.53), (0.27, 0.49), (0.33, 0.60),
                (0.41, 0.55), (0.50, 0.71), (0.59, 0.55), (0.67, 0.60),
                (0.73, 0.49), (0.82, 0.53), (0.90, 0.26), (0.67, 0.40),
                (0.57, 0.43), (0.55, 0.31),
            ]
            let fangOutline: [(CGFloat, CGFloat)] = [
                (0.18, 0.27), (0.50, 0.36), (0.82, 0.27),
                (0.70, 0.64), (0.61, 0.45), (0.50, 0.49),
                (0.39, 0.45), (0.30, 0.64),
            ]
            let outline = motif == .bat ? batOutline : fangOutline
            var emblem = Path()
            emblem.addLines(outline.map { point($0.0, $0.1) })
            emblem.closeSubpath()
            context.fill(emblem, with: .color(ink))
            context.stroke(
                emblem,
                with: .color(accent),
                style: StrokeStyle(lineWidth: side * 0.016, lineJoin: .round)
            )
        }
        .accessibilityHidden(true)
    }

    private func drawMonogram(
        in context: GraphicsContext,
        point: (CGFloat, CGFloat) -> CGPoint
    ) {
        func polygon(_ vertices: [(CGFloat, CGFloat)]) -> Path {
            var path = Path()
            path.addLines(vertices.map { point($0.0, $0.1) })
            path.closeSubpath()
            return path
        }

        // Cut the center out of the angular O so the backdrop shows through.
        var letterO = polygon([
            (0.18, 0.26), (0.35, 0.26), (0.43, 0.35), (0.43, 0.65),
            (0.35, 0.74), (0.18, 0.74), (0.10, 0.65), (0.10, 0.35),
        ])
        letterO.addPath(
            polygon([
                (0.23, 0.36), (0.30, 0.36), (0.33, 0.40), (0.33, 0.60),
                (0.30, 0.64), (0.23, 0.64), (0.20, 0.60), (0.20, 0.40),
            ])
        )

        let letterV = polygon([
            (0.55, 0.26), (0.66, 0.30), (0.73, 0.57),
            (0.80, 0.30), (0.92, 0.26), (0.78, 0.70), (0.73, 0.78),
            (0.68, 0.70),
        ])
        let letterFill = GraphicsContext.Shading.linearGradient(
            Gradient(stops: [
                .init(
                    color: Color(red: 1, green: 0.94, blue: 0.89),
                    location: 0
                ),
                .init(
                    color: Color(red: 0.96, green: 0.82, blue: 0.78),
                    location: 0.56
                ),
                .init(color: accent, location: 1),
            ]),
            startPoint: point(0.5, 0.26),
            endPoint: point(0.5, 0.78)
        )
        context.fill(letterO, with: letterFill, style: FillStyle(eoFill: true))
        context.fill(letterV, with: letterFill)

        for y: CGFloat in [0.43, 0.57] {
            let diamond = polygon([
                (0.50, y - 0.036), (0.535, y), (0.50, y + 0.036), (0.465, y),
            ])
            context.fill(diamond, with: .color(accent))
        }
    }
}

struct OmenArtwork: View {
    let poster: Bool
    var motif = OmenMotif.monogram
    var title = "Omen of Vampires"
    var subtitle = "Die Nacht gehört dir"
    var accent = Color(red: 0.79, green: 0.20, blue: 0.33)
    var background = Color(red: 0.079, green: 0.044, blue: 0.095)

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width

            ZStack {
                background
                RadialGradient(
                    colors: [accent.opacity(0.24), .clear],
                    center: .init(x: 0.53, y: poster ? 0.34 : 0.45),
                    startRadius: 0,
                    endRadius: width * 0.74
                )
                if poster {
                    VStack(spacing: width * 0.038) {
                        OmenMark(motif: motif, accent: accent)
                            .frame(width: width * 0.77, height: width * 0.77)
                        Text(title)
                            .font(
                                .system(
                                    size: width * 0.106,
                                    weight: .black,
                                    design: .serif
                                )
                            )
                            .lineLimit(2)
                            .minimumScaleFactor(0.44)
                            .foregroundStyle(
                                Color(red: 0.99, green: 0.91, blue: 0.87)
                            )
                        if !subtitle.isEmpty {
                            Text(subtitle)
                                .font(
                                    .system(
                                        size: width * 0.047,
                                        weight: .semibold
                                    )
                                )
                                .lineLimit(2)
                                .minimumScaleFactor(0.5)
                                .foregroundStyle(.white.opacity(0.78))
                        }
                    }
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, width * 0.08)
                } else {
                    OmenMark(motif: motif, accent: accent)
                        .padding(width * 0.10)
                }
            }
        }
        .clipped()
    }
}
