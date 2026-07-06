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
                    style: params.style
                )
            },
            toolbar: { params in
                // The toolbar is only rendered when the user
                // enables suggestions; otherwise the strip
                // above the top key row is removed entirely.
                if DyslexicSettings.isSuggestionToolbarEnabled {
                    params.view
                        .font(.custom(OpenDyslexicFont.regular, size: 14))
                } else {
                    EmptyView()
                }
            }
        )
        .keyboardButtonStyle { params in
            var style = params.standardStyle(for: keyboardContext)
            // The standard style sets nativeFont, which takes
            // precedence over keyboardFont — clear it.
            style.nativeFont = nil
            style.keyboardFont = dyslexicFont(for: params.action)
            style.fontWeight = nil
            return style
        }
    }

    private func dyslexicFont(for action: KeyboardAction) -> KeyboardFont {
        let standardSize = action.standardButtonFontSize(for: keyboardContext)
        let size = standardSize * Self.fontScale
        let name = action.isPrimaryAction
            ? OpenDyslexicFont.bold
            : OpenDyslexicFont.regular
        return .custom(name, size: size)
    }
}
