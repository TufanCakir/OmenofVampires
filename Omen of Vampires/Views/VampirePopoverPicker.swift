//
//  VampirePopoverPicker.swift
//  Omen of Vampires
//
//  Created by Tufan Cakir on 11.12.26.
//

import SwiftUI

struct VampirePopoverPicker<Value: Hashable>: View {
    struct Option: Identifiable {
        let id: Value
        let title: Text
    }

    private let title: LocalizedStringKey
    private let options: [Option]
    @Binding private var selection: Value
    @State private var isPresented = false

    init(
        _ title: LocalizedStringKey,
        selection: Binding<Value>,
        options: [Option]
    ) {
        self.title = title
        self.options = options
        _selection = selection
    }

    var body: some View {
        let currentOption = options.first { $0.id == selection }

        Button {
            isPresented = true
        } label: {
            HStack(spacing: 10) {
                Text(title)
                    .foregroundStyle(VampireTheme.text)
                Spacer(minLength: 10)
                if let currentOption {
                    currentOption.title
                        .multilineTextAlignment(.trailing)
                }
                Image(systemName: "chevron.down")
                    .font(.footnote.weight(.semibold))
                    .accessibilityHidden(true)
            }
            .font(VampireTheme.menuFont)
            .foregroundStyle(VampireTheme.accent)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(title))
        .accessibilityValue(currentOption?.title ?? Text(""))
        .popover(isPresented: $isPresented, attachmentAnchor: .rect(.bounds)) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(VampireTheme.text.opacity(0.75))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.horizontal, 12)

                ForEach(options) { option in
                    let selected = option.id == selection

                    Button {
                        selection = option.id
                        isPresented = false
                    } label: {
                        HStack(spacing: 12) {
                            option.title
                            Spacer(minLength: 0)
                            if selected {
                                Image(systemName: "checkmark")
                                    .font(.footnote.weight(.bold))
                                    .accessibilityHidden(true)
                            }
                        }
                        .font(VampireTheme.menuFont)
                        .foregroundStyle(
                            selected ? VampireTheme.accent : VampireTheme.text
                        )
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            .padding(12)
            .frame(width: 248)
            .presentationCompactAdaptation(.popover)
        }
    }
}
