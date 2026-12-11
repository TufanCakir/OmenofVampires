//
//  VampireShopView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import SwiftUI

struct VampireShopView: View {
    let progress: CampaignProgress
    let equipOrBuy: (VampireCharacter) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var character = VampireCharacter.classic
    @State private var capture = StudioCapture()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    Label(
                        "\(progress.credits) Credits",
                        systemImage: "hexagon.fill"
                    )
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(VampireTheme.accent)

                    StudioSceneView(
                        capture: capture,
                        subject: .vampire,
                        level: nil,
                        usesEnvironment: false,
                        accent: UIColor(gameHex: character.cloak),
                        background: UIColor(gameHex: "130D19"),
                        rotation: -0.29,
                        shopCharacter: character
                    )
                    .frame(height: 226)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .accessibilityHidden(true)

                    VStack(spacing: 3) {
                        ForEach(VampireCharacter.allCases) { option in
                            Button {
                                character = option
                            } label: {
                                HStack {
                                    Label {
                                        Text(option.name)
                                    } icon: {
                                        Image(systemName: option.emblem)
                                    }
                                    Spacer()
                                    if progress.active == option {
                                        Text("Aktiv")
                                    } else if progress.owned.contains(option) {
                                        Text("Freigeschaltet")
                                    } else {
                                        Text("\(option.price) Credits")
                                    }
                                }
                                .font(.subheadline)
                            }
                            .buttonStyle(
                                VampireMenuButtonStyle(
                                    isSelected: character == option
                                )
                            )
                            .accessibilityAddTraits(
                                character == option ? .isSelected : []
                            )
                        }
                    }

                    ShopAction(
                        character: character,
                        progress: progress,
                        equipOrBuy: equipOrBuy
                    )
                }
                .frame(maxWidth: 430)
                .padding(20)
                .frame(maxWidth: .infinity)
            }
            .background(VampireTheme.background.ignoresSafeArea())
            .navigationTitle("Shop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                        .tint(VampireTheme.accent)
                }
            }
        }
        .onAppear { character = progress.active }
    }
}

private struct ShopAction: View {
    let character: VampireCharacter
    let progress: CampaignProgress
    let equipOrBuy: (VampireCharacter) -> Void

    var body: some View {
        let owned = progress.owned.contains(character)
        let active = progress.active == character

        VStack(spacing: 8) {
            Button {
                equipOrBuy(character)
            } label: {
                if active {
                    Text("Ausgerüstet")
                } else if owned {
                    Text("Ausrüsten")
                } else {
                    Text("Für \(character.price) Credits kaufen")
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(VampireTheme.accent)
            .disabled(active || (!owned && progress.credits < character.price))

            Text("Beim ersten Abschluss eines Levels verdienst du Credits.")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}
