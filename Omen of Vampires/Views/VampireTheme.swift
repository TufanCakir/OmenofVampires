//
//  VampireTheme.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import SwiftUI

enum VampireTheme {
    static let background = Color.black
    static let text = Color(red: 0.96, green: 0.91, blue: 0.89)
    static let accent = Color(red: 0.94, green: 0.37, blue: 0.46)
    static let titleFont = Font.system(
        .largeTitle,
        design: .serif,
        weight: .black
    )
    static let menuFont = Font.system(.title2, design: .serif, weight: .bold)
}

struct VampireMenuButtonStyle: ButtonStyle {
    let isSelected: Bool
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(VampireTheme.menuFont)
            .foregroundStyle(
                isSelected ? VampireTheme.accent : VampireTheme.text
            )
            .multilineTextAlignment(.center)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
            .opacity(isEnabled ? (configuration.isPressed ? 0.72 : 1) : 0.4)
    }
}
