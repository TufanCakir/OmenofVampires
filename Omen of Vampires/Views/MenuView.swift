//
//  MenuView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import SwiftUI

struct MenuView: View {
    private enum Item: Equatable {
        case play
        case levels
        case studio
        case shop
        case level(String)
        case back
    }

    let levels: [GameLevel]
    let failedToLoad: Bool
    let play: () -> Void
    let openLevel: (String) -> Void
    let openStudio: () -> Void
    let openShop: () -> Void

    @State private var selectedItem: Item?
    @State private var showingLevels = false

    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                MenuHeading(showingLevels: showingLevels)

                if failedToLoad {
                    Text("Die Leveldateien konnten nicht geladen werden.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(VampireTheme.text)
                }

                VStack(spacing: 8) {
                    if showingLevels {
                        ForEach(levels) { level in
                            menuButton(
                                .level(level.id),
                                label: Text(level.title)
                            ) {
                                openLevel(level.id)
                            }
                        }
                        menuButton(.back, label: Text("Zurück")) {
                            showingLevels = false
                        }
                    } else {
                        menuButton(.play, label: Text("Play"), action: play)
                            .disabled(levels.isEmpty)
                        menuButton(.levels, label: Text("Levelauswahl")) {
                            showingLevels = true
                        }
                        .disabled(levels.isEmpty)
                        menuButton(.shop, label: Text("Shop"), action: openShop)
                        menuButton(
                            .studio,
                            label: Text("Artwork-Studio"),
                            action: openStudio
                        )
                    }
                }
            }
            .frame(maxWidth: 420)
            .padding(24)
            .frame(maxWidth: .infinity)
        }
        .defaultScrollAnchor(.center, for: .alignment)
        .background(VampireTheme.background.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }

    private func menuButton(
        _ item: Item,
        label: Text,
        action: @escaping () -> Void
    ) -> some View {
        let isSelected = selectedItem == item

        return Button {
            if selectedItem == item {
                selectedItem = nil
                action()
            } else {
                selectedItem = item
            }
        } label: {
            label
        }
        .buttonStyle(VampireMenuButtonStyle(isSelected: isSelected))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(
            isSelected
                ? Text("Erneut aktivieren zum Öffnen.")
                : Text("Aktivieren zum Auswählen.")
        )
    }
}

private struct MenuHeading: View {
    let showingLevels: Bool

    var body: some View {
        VStack(spacing: 16) {
            OmenMark(accent: VampireTheme.accent)
                .frame(width: 156, height: 110)

            Group {
                if showingLevels {
                    Text("Levelauswahl")
                } else {
                    Text("Omen of Vampires")
                }
            }
            .font(VampireTheme.titleFont)
            .foregroundStyle(VampireTheme.text)
            .multilineTextAlignment(.center)
            .accessibilityAddTraits(.isHeader)
        }
    }
}
