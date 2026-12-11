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
    @State private var showingShop = false
    @AppStorage("omen.campaign.progress") private var progressData = Data()

    private var progress: CampaignProgress {
        CampaignProgress(stored: progressData)
    }

    var body: some View {
        Group {
            if let index = activeLevelIndex {
                GameView(
                    level: levels[index],
                    character: progress.active,
                    completeLevel: {
                        updateProgress { $0.complete(levels[index]) }
                    },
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
                    openStudio: { showingStudio = true },
                    openShop: { showingShop = true }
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
        .sheet(isPresented: $showingShop) {
            VampireShopView(progress: progress) { character in
                updateProgress { $0.equipOrBuy(character) }
            }
        }
    }

    private func updateProgress(_ change: (inout CampaignProgress) -> Void) {
        var next = progress
        change(&next)
        if let data = try? JSONEncoder().encode(next) {
            progressData = data
        }
    }
}
