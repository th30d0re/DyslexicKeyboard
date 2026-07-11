//
//  DyslexicKeyboardView.swift
//  DyslexicKeys
//

import KeyboardKit
import SwiftUI

/// A standard KeyboardKit keyboard with every key restyled
/// to use the OpenDyslexic font.
struct DyslexicKeyboardView: View {

    init(services: Keyboard.Services, state: Keyboard.State) {
        self.services = services
        self.state = state
        self._keyboardContext = ObservedObject(wrappedValue: state.keyboardContext)
    }

    private let services: Keyboard.Services
    private let state: Keyboard.State

    /// KeyboardView computes its layout once at init, so this
    /// view must re-render when the context (case, type, locale)
    /// changes. Plain `services`/`state` references never change,
    /// which makes SwiftUI skip the body — observing the context
    /// keeps the layout in sync.
    @ObservedObject private var keyboardContext: KeyboardContext

    /// Tracks whether the user tapped the emoji search bar and
    /// is currently typing a query on the alphabetic keyboard.
    @State private var isSearchingEmojis = false

    /// OpenDyslexic has heavy bottom-weighted glyphs and a
    /// tall x-height, so it renders larger than the system
    /// font at the same point size. Scale down to fit keys.
    private static let fontScale: CGFloat = 0.78

    var body: some View {
        KeyboardView(
            state: state,
            services: services,
            buttonContent: { $0.view },
            buttonView: { $0.view },
            collapsedView: { $0.view },
            emojiKeyboard: { params in
                // The open-source KeyboardKit tier only ships
                // an empty placeholder emoji keyboard, and the
                // emoji key is removed from the layout unless
                // a custom view is injected here.
                DyslexicEmojiKeyboard(
                    services: services,
                    state: state,
                    style: params.style,
                    isSearching: $isSearchingEmojis
                )
            },
            toolbar: { params in
                // During emoji search, replace the standard
                // suggestion toolbar with horizontally scrolling
                // emoji results that match the typed query.
                if isSearchingEmojis {
                    EmojiSearchToolbar(
                        services: services,
                        state: state,
                        onCancel: {
                            isSearchingEmojis = false
                            state.keyboardContext.keyboardType = .emojis
                        }
                    )
                } else if DyslexicSettings.isSuggestionToolbarEnabled {
                    params.view
                } else {
                    EmptyView()
                }
            }
        )
        // A plain .font() modifier doesn't reach the toolbar
        // items — they draw with the style's titleFont — so
        // the font is restyled through the toolbar style.
        .autocompleteToolbarStyle(Self.toolbarStyle)
        .keyboardButtonStyle { params in
            var style = params.standardStyle(for: keyboardContext)
            // The standard style sets nativeFont, which takes
            // precedence over keyboardFont — clear it.
            style.nativeFont = nil
            style.keyboardFont = dyslexicFont(for: params.action)
            style.fontWeight = nil
            return style
        }
        .onChange(of: keyboardContext.keyboardType) { newType in
            // Leaving the alphabetic keyboard exits emoji search.
            if newType != .alphabetic {
                isSearchingEmojis = false
            }
        }
    }

    /// The standard toolbar style with both item fonts
    /// swapped for OpenDyslexic. Starting from the standard
    /// styles keeps the autocorrect item's background.
    private static let toolbarStyle: Autocomplete.ToolbarStyle = {
        var item = Autocomplete.ToolbarItemStyle.standard
        item.titleFont = .custom(OpenDyslexicFont.regular, size: 14)
        var autocorrectItem = Autocomplete.ToolbarItemStyle.standardAutocorrect
        autocorrectItem.titleFont = .custom(OpenDyslexicFont.bold, size: 14)
        return .init(item: item, autocorrectItem: autocorrectItem)
    }()

    private func dyslexicFont(for action: KeyboardAction) -> KeyboardFont {
        let standardSize = action.standardButtonFontSize(for: keyboardContext)
        let size = standardSize * Self.fontScale
        let name = action.isPrimaryAction
            ? OpenDyslexicFont.bold
            : OpenDyslexicFont.regular
        return .custom(name, size: size)
    }
}

/// A toolbar that shows emoji search results above the
/// alphabetic keys while the user is typing an emoji query.
private struct EmojiSearchToolbar: View {

    let services: Keyboard.Services
    let state: Keyboard.State
    let onCancel: () -> Void

    /// The text document proxy does not publish changes when
    /// the user types, so the current search word is polled on
    /// a short timer while this toolbar is visible.
    @State private var query = ""

    private var matchingEmojis: [Emoji] {
        guard !query.isEmpty else { return [] }
        return Emoji.all.matching(query, in: state.keyboardContext.locale)
    }

    var body: some View {
        HStack(spacing: 8) {
            Button {
                onCancel()
            } label: {
                Text("Cancel")
                    .font(.custom(OpenDyslexicFont.regular, size: 14))
                    .foregroundStyle(.primary)
            }
            .buttonStyle(.plain)

            Divider()

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    if matchingEmojis.isEmpty {
                        Text("No matching emojis")
                            .font(.custom(OpenDyslexicFont.regular, size: 14))
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(matchingEmojis, id: \.char) { emoji in
                            Button {
                                insert(emoji)
                            } label: {
                                Text(emoji.char)
                                    .font(.title2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
        .padding(.horizontal, 8)
        .frame(height: 44)
        .background(Color.keyboardBackground)
        .onAppear { startRefreshTimer() }
        .onDisappear { stopRefreshTimer() }
    }

    /// Inserts the picked emoji and removes the search query
    /// word so the result behaves like the standard iOS emoji
    /// search.
    private func insert(_ emoji: Emoji) {
        state.keyboardContext.textDocumentProxy.replaceCurrentWord(with: emoji.char)
        services.actionHandler.triggerFeedback(for: .release, on: .emoji(emoji))
        EmojiCategory.Persisted.recent.addEmoji(emoji)
    }

    // MARK: - Query refresh timer

    @State private var refreshTimer: Timer?

    private func startRefreshTimer() {
        guard refreshTimer == nil else { return }
        query = state.keyboardContext.textDocumentProxy.currentWord ?? ""
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            let newQuery = state.keyboardContext.textDocumentProxy.currentWord ?? ""
            if newQuery != query {
                query = newQuery
            }
        }
    }

    private func stopRefreshTimer() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }
}
