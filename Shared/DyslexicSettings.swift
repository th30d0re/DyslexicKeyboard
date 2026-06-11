//
//  DyslexicSettings.swift
//  DyslexicKeyboard
//
//  Shared between the app and the keyboard extension via App Group.
//

import Foundation

/// Settings shared between the host app and the keyboard
/// extension through App Group UserDefaults.
enum DyslexicSettings {

    static let appGroupId = "group.com.emmanuel.DyslexicKeyboard"

    private static let hapticsEnabledKey = "hapticsEnabled"
    private static let hapticIntensityKey = "hapticIntensity"
    private static let suggestionsEnabledKey = "suggestionsEnabled"

    private static var store: UserDefaults {
        UserDefaults(suiteName: appGroupId) ?? .standard
    }

    /// Whether key presses trigger haptic feedback. Default true.
    static var isHapticFeedbackEnabled: Bool {
        get { store.object(forKey: hapticsEnabledKey) as? Bool ?? true }
        set { store.set(newValue, forKey: hapticsEnabledKey) }
    }

    /// Whether the suggestion toolbar is shown above the
    /// keys. Default true.
    static var isSuggestionToolbarEnabled: Bool {
        get { store.object(forKey: suggestionsEnabledKey) as? Bool ?? true }
        set { store.set(newValue, forKey: suggestionsEnabledKey) }
    }

    /// Haptic strength in 0.1...1.0. Default 0.7.
    static var hapticIntensity: Double {
        get {
            let value = store.object(forKey: hapticIntensityKey) as? Double ?? 0.7
            return min(max(value, 0.1), 1.0)
        }
        set { store.set(newValue, forKey: hapticIntensityKey) }
    }
}
