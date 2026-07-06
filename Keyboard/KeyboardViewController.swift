//
//  KeyboardViewController.swift
//  DyslexicKeys
//

import KeyboardKit
import SwiftUI

/// The OpenDyslexic keyboard extension.
///
/// Registers the OpenDyslexic fonts with the extension
/// process, then renders a standard KeyboardKit keyboard
/// restyled with the OpenDyslexic typeface.
class KeyboardViewController: KeyboardInputViewController {

    override func viewDidLoad() {
        OpenDyslexicFont.registerAll()
        super.viewDidLoad()
        enableExperimentalKeyboardTypeChangeTracking()
        setup(for: .dyslexic) { [weak self] _ in
            guard let self else { return }
            self.services.actionHandler = DyslexicActionHandler(controller: self)
            self.services.autocompleteService = DyslexicAutocompleteService()
            self.services.layoutService = DyslexicLayoutService()
            self.state.feedbackContext.settings.isHapticFeedbackEnabled = true
            self.state.autocompleteContext.settings.isAutocompleteEnabled =
                DyslexicSettings.isSuggestionToolbarEnabled
        }
    }

    override func viewWillSetupKeyboardView() {
        setupKeyboardView { controller in
            DyslexicKeyboardView(
                services: controller.services,
                state: controller.state
            )
        }
    }
}

extension KeyboardApp {

    /// The shared app definition for this keyboard. No
    /// license key is needed for the open-source features.
    static var dyslexic: KeyboardApp {
        .init(
            name: "OpenDyslexic Keyboard",
            appGroupId: DyslexicSettings.appGroupId
        )
    }
}
