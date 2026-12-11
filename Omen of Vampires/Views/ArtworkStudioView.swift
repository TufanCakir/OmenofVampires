//
//  ArtworkStudioView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import Photos
import SwiftUI

struct ArtworkStudioView: View {
    private enum Format: String, CaseIterable, Identifiable {
        case icon = "App-Icon"
        case poster = "Social-Poster"

        var id: Self { self }
        var width: CGFloat { self == .icon ? 1024 : 1080 }
        var height: CGFloat { self == .icon ? 1024 : 1350 }
    }

    let levels: [GameLevel]

    @Environment(\.dismiss) private var dismiss
    @State private var format = Format.icon
    @State private var motif = OmenMotif.monogram
    @State private var subject = StudioSubject.logo
    @State private var levelID: String?
    @State private var usesEnvironment = false
    @State private var usesLevelPalette = false
    @State private var rotation = -18.0
    @State private var capture = StudioCapture()
    @State private var title = "Omen of Vampires"
    @State private var subtitle = "Die Nacht gehört dir"
    @State private var accent = Color(red: 0.79, green: 0.20, blue: 0.33)
    @State private var background = Color(red: 0.079, green: 0.044, blue: 0.095)
    @State private var saving = false
    @State private var status: String?

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                let ratio = format.width / format.height
                let width = min(
                    320,
                    proxy.size.width - 32,
                    proxy.size.height * 0.46 * ratio
                )

                VStack(spacing: 0) {
                    preview
                        .frame(
                            width: max(width, 1),
                            height: max(width / ratio, 1)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.vertical, 8)
                        .accessibilityLabel("Vorschau für \(format.rawValue)")

                    Form {
                        VampirePopoverPicker(
                            "Format",
                            selection: $format,
                            options: Format.allCases.map {
                                .init(id: $0, title: Text($0.rawValue))
                            }
                        )

                        Section("Motiv") {
                            VampirePopoverPicker(
                                "Figur",
                                selection: $subject,
                                options: StudioSubject.allCases.map {
                                    .init(id: $0, title: Text($0.rawValue))
                                }
                            )
                            if subject == .logo || format == .poster {
                                VampirePopoverPicker(
                                    "Logo",
                                    selection: $motif,
                                    options: OmenMotif.allCases.map {
                                        .init(id: $0, title: Text($0.rawValue))
                                    }
                                )
                            }
                            if subject != .logo {
                                Slider(value: $rotation, in: -180...180) {
                                    Text("Figur drehen")
                                }
                            }
                        }

                        Section("Kulisse und Farben") {
                            if !levels.isEmpty {
                                VampirePopoverPicker(
                                    "Level",
                                    selection: $levelID,
                                    options: levels.map {
                                        .init(
                                            id: Optional($0.id),
                                            title: Text($0.title)
                                        )
                                    }
                                )
                                Toggle(
                                    "Level als Hintergrund",
                                    isOn: $usesEnvironment
                                )
                                Toggle(
                                    "Levelpalette verwenden",
                                    isOn: $usesLevelPalette
                                )
                            }
                            if !usesLevelPalette || selectedLevel == nil {
                                ColorPicker(
                                    "Akzentfarbe",
                                    selection: $accent,
                                    supportsOpacity: false
                                )
                                if !usesEnvironment {
                                    ColorPicker(
                                        "Hintergrundfarbe",
                                        selection: $background,
                                        supportsOpacity: false
                                    )
                                }
                            }
                        }

                        if format == .poster {
                            Section("Postertext") {
                                TextField("Titel", text: $title)
                                TextField("Untertitel", text: $subtitle)
                            }
                        }

                        Section {
                            Button {
                                Task { await saveToPhotos() }
                            } label: {
                                Label(
                                    saving
                                        ? "Wird gespeichert …"
                                        : "In Fotos speichern",
                                    systemImage: "square.and.arrow.down"
                                )
                            }
                            .disabled(saving)
                            if let status {
                                Text(status)
                                    .foregroundStyle(.secondary)
                            }
                        } footer: {
                            Text(
                                "PNG · \(Int(format.width)) × \(Int(format.height)) Pixel"
                            )
                        }
                    }
                    .disabled(saving)
                }
            }
            .onAppear {
                if levelID == nil {
                    levelID = levels.first?.id
                }
            }
            .navigationTitle("Artwork-Studio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
            }

        }
    }

    private var selectedLevel: GameLevel? {
        levels.first { $0.id == levelID } ?? levels.first
    }

    private var usesScene: Bool { subject != .logo || usesEnvironment }

    private var activeAccent: Color {
        guard usesLevelPalette, let level = selectedLevel else { return accent }
        let color =
            switch subject {
            case .logo: level.theme.relic
            case .vampire: level.theme.cloak
            case .guardian: level.patrols.first?.armor ?? level.theme.relic
            }
        return Color(uiColor: UIColor(gameHex: color))
    }

    private var activeBackground: Color {
        guard usesLevelPalette, let level = selectedLevel else {
            return background
        }
        return Color(uiColor: UIColor(gameHex: level.theme.skyHorizon))
    }

    private var artwork: OmenArtwork {
        OmenArtwork(
            poster: format == .poster,
            motif: motif,
            title: title,
            subtitle: subtitle,
            accent: activeAccent,
            background: activeBackground
        )
    }

    @ViewBuilder
    private var preview: some View {
        if usesScene {
            stage {
                StudioSceneView(
                    capture: capture,
                    subject: subject,
                    level: selectedLevel,
                    usesEnvironment: usesEnvironment,
                    accent: UIColor(activeAccent),
                    background: UIColor(activeBackground),
                    rotation: Float(rotation) * .pi / 180
                )
            }
        } else {
            artwork
        }
    }

    private func stage<Backdrop: View>(@ViewBuilder background: () -> Backdrop)
        -> some View
    {
        StudioComposition(
            poster: format == .poster,
            subject: subject,
            motif: motif,
            accent: activeAccent,
            title: title,
            subtitle: subtitle,
            backdrop: background()
        )
    }

    @MainActor
    private func saveToPhotos() async {
        saving = true
        status = nil
        defer { saving = false }

        let data: Data?
        if usesScene {
            guard let image = await capture.snapshot() else {
                showStatus("Die 3D-Vorschau konnte nicht aufgenommen werden.")
                return
            }
            data = renderPNG {
                stage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                }
            }
        } else {
            data = renderPNG { artwork }
        }
        guard let data else {
            showStatus("Das Bild konnte nicht gerendert werden.")
            return
        }

        let permission = await PHPhotoLibrary.requestAuthorization(
            for: .addOnly
        )
        guard permission == .authorized || permission == .limited else {
            showStatus(
                "Erlaube den Fotoexport für Omen of Vampires in den iPhone-Einstellungen."
            )
            return
        }

        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.forAsset().addResource(
                    with: .photo,
                    data: data,
                    options: nil
                )
            }
            showStatus("Das PNG wurde in Fotos gespeichert.")
        } catch {
            showStatus("Das Bild konnte nicht in Fotos gespeichert werden.")
        }
    }

    @MainActor
    private func renderPNG<Content: View>(@ViewBuilder content: () -> Content)
        -> Data?
    {
        let renderer = ImageRenderer(
            content: content().frame(width: format.width, height: format.height)
        )
        renderer.isOpaque = true
        return renderer.uiImage?.pngData()
    }

    private func showStatus(_ message: String) {
        status = message
    }
}

private struct StudioComposition<Backdrop: View>: View {
    let poster: Bool
    let subject: StudioSubject
    let motif: OmenMotif
    let accent: Color
    let title: String
    let subtitle: String
    let backdrop: Backdrop

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let logoSize = width * (subject == .logo ? 0.7 : 0.16)

            ZStack(alignment: .bottom) {
                backdrop
                    .frame(width: width, height: proxy.size.height)
                    .clipped()

                if poster {
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.94)],
                        startPoint: .center,
                        endPoint: .bottom
                    )
                    VStack(spacing: width * 0.018) {
                        OmenMark(motif: motif, accent: accent)
                            .frame(width: logoSize, height: logoSize)
                        Text(title)
                            .font(
                                .system(
                                    size: width * 0.091,
                                    weight: .black,
                                    design: .serif
                                )
                            )
                            .lineLimit(2)
                            .minimumScaleFactor(0.44)
                        if !subtitle.isEmpty {
                            Text(subtitle)
                                .font(
                                    .system(
                                        size: width * 0.042,
                                        weight: .semibold
                                    )
                                )
                                .lineLimit(2)
                                .minimumScaleFactor(0.5)
                        }
                    }
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding(.horizontal, width * 0.07)
                    .padding(.bottom, width * 0.07)
                } else if subject == .logo {
                    OmenMark(motif: motif, accent: accent)
                        .frame(width: logoSize, height: logoSize)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
        }
        .clipped()
    }
}
