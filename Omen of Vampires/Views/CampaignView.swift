//
//  CampaignView.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import SwiftUI

struct CampaignView: View {
    @State private var levels: [GameLevel] = []
    @State private var activeLevelIndex: Int?
    @State private var failedToLoad = false
    @State private var showingStudio = false

    var body: some View {
        Group {
            if let index = activeLevelIndex {
                GameView(
                    level: levels[index],
                    nextLevel: index + 1 < levels.count
                        ? { activeLevelIndex = index + 1 } : nil,
                    exit: { activeLevelIndex = nil }
                )
                .id(levels[index].id)
            } else {
                MenuView(
                    levels: levels,
                    failedToLoad: failedToLoad,
                    play: {
                        if !levels.isEmpty {
                            activeLevelIndex = 0
                        }
                    },
                    openLevel: { id in
                        activeLevelIndex = levels.firstIndex { $0.id == id }
                    },
                    openStudio: { showingStudio = true }
                )
            }
        }
        .preferredColorScheme(.dark)
        .task {
            do {
                levels = try GameLevel.load()
            } catch {
                failedToLoad = true
            }
        }
        .sheet(isPresented: $showingStudio) {
            ArtworkStudioView(levels: levels)
        }
    }
}
