//
//  VampireCharacter.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import Foundation

enum VampireCharacter: String, CaseIterable, Identifiable, Codable {
    case classic
    case ash
    case frost
    case eclipse

    var id: Self { self }

    var name: LocalizedStringResource {
        switch self {
        case .classic: "Mondvampir"
        case .ash: "Aschenfürst"
        case .frost: "Frostblut"
        case .eclipse: "Nachtkrone"
        }
    }

    var emblem: String {
        switch self {
        case .classic: "moon"
        case .ash: "flame"
        case .frost: "snowflake"
        case .eclipse: "crown"
        }
    }

    var cloak: String {
        switch self {
        case .classic: "780E2B"
        case .ash: "A83C25"
        case .frost: "427D9D"
        case .eclipse: "664694"
        }
    }

    var price: Int {
        switch self {
        case .classic: 0
        case .ash: 100
        case .frost: 210
        case .eclipse: 320
        }
    }
}

struct CampaignProgress: Codable {
    private(set) var credits = 100
    private(set) var owned: Set<VampireCharacter> = [.classic]
    private(set) var active = VampireCharacter.classic
    private(set) var completed: Set<String> = []

    init() {}

    init(stored data: Data) {
        self = (try? JSONDecoder().decode(Self.self, from: data)) ?? Self()
    }

    mutating func complete(_ level: GameLevel) {
        if completed.insert(level.id).inserted {
            credits += level.creditReward ?? 80
        }
    }

    mutating func equipOrBuy(_ character: VampireCharacter) {
        if !owned.contains(character) {
            guard credits >= character.price else { return }
            credits -= character.price
            owned.insert(character)
        }
        active = character
    }
}
