//
//  DyslexicEmojiKeyboard.swift
//  DyslexicKeys
//

import KeyboardKit
import SwiftUI

/// A custom emoji keyboard for the open-source KeyboardKit
/// tier, which only ships an empty placeholder emoji view.
///
/// Shows a horizontally scrolling emoji grid for the picked
/// category, with a bottom menu holding an ABC return key,
/// the category icons, and a backspace key. Emoji taps are
/// routed through the standard action handler so insertion,
/// haptics and autocomplete behave like regular key presses.
struct DyslexicEmojiKeyboard: View {

    init(
        services: Keyboard.Services,
        state: Keyboard.State,
        style: Emoji.KeyboardStyle
    ) {
        self.services = services
        self.state = state
        self.style = style
    }

    private let services: Keyboard.Services
    private let state: Keyboard.State
    private let style: Emoji.KeyboardStyle

    @State private var selectedCategoryId: EmojiCategory.ID = EmojiCategory.smileysAndPeople.id

    /// Recents (when any exist) followed by the standard
    /// Apple-ordered categories.
    private var categories: [EmojiCategory] {
        let recent = EmojiCategory.persisted(.recent)
        let standard = EmojiCategory.standardCategories
        return recent.hasEmojis ? [recent] + standard : standard
    }

    private var selectedCategory: EmojiCategory {
        categories.category(withId: selectedCategoryId)
            ?? .smileysAndPeople
    }

    var body: some View {
        VStack(spacing: 4) {
            title
            grid
            menu
        }
        .padding(.horizontal, style.horizontalPadding)
        .padding(.vertical, style.verticalPadding)
        .onAppear {
            let recent = EmojiCategory.persisted(.recent)
            if recent.hasEmojis { selectedCategoryId = recent.id }
        }
    }

    private var title: some View {
        Text(selectedCategory.localizedName)
            .font(.custom(OpenDyslexicFont.regular, size: 12))
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(style.categoryTitlePadding)
    }

    private var grid: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHGrid(
                rows: Array(
                    repeating: GridItem(.fixed(style.itemSize), spacing: 0),
                    count: style.rows
                ),
                spacing: style.horizontalItemSpacing
            ) {
                ForEach(selectedCategory.emojis, id: \.char) { emoji in
                    Button {
                        services.actionHandler.handle(.release, on: .emoji(emoji))
                        EmojiCategory.Persisted.recent.addEmoji(emoji)
                    } label: {
                        Text(emoji.char)
                            .font(style.itemFont)
                            .frame(width: style.itemSize, height: style.itemSize)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(height: style.totalHeight)
        .id(selectedCategoryId)   // Reset scroll position on category change.
    }

    private var menu: some View {
        HStack(spacing: 0) {
            Button {
                // Keyboard type switches are press actions in
                // KeyboardKit; their release action is nil.
                services.actionHandler.handle(.press, on: .keyboardType(.alphabetic))
            } label: {
                Text("ABC")
                    .font(.custom(OpenDyslexicFont.bold, size: 12))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, minHeight: 32)
            }
            .buttonStyle(.plain)

            ForEach(categories) { category in
                Button {
                    selectedCategoryId = category.id
                } label: {
                    category.symbolIcon
                        .font(.system(size: style.menuIconSize))
                        .foregroundStyle(
                            category.id == selectedCategoryId
                                ? Color.primary
                                : Color.secondary
                        )
                        .frame(
                            minWidth: style.menuSelectionSize,
                            minHeight: style.menuSelectionSize
                        )
                        .background(
                            category.id == selectedCategoryId
                                ? style.menuSelectionColor
                                : .clear,
                            in: Circle()
                        )
                        .frame(maxWidth: .infinity, minHeight: 32)
                }
                .buttonStyle(.plain)
            }

            Button {
                services.actionHandler.handle(.release, on: .backspace)
            } label: {
                Image.keyboardBackspace
                    .font(.system(size: style.menuIconSize))
                    .frame(maxWidth: .infinity, minHeight: 32)
            }
            .buttonStyle(.plain)
        }
        .padding(.bottom, 4)
    }
}
