//
//  DyslexicActionHandler.swift
//  DyslexicKeys
//

import KeyboardKit
import UIKit

/// A standard action handler that replaces KeyboardKit's
/// haptic feedback with an impact generator whose intensity
/// is controlled by the user via the host app.
///
/// Haptics inside a keyboard extension require Full Access
/// ("Allow Full Access" in Settings); without it the calls
/// are silently ignored by the system.
final class DyslexicActionHandler: KeyboardAction.StandardActionHandler {

    private let impactGenerator = UIImpactFeedbackGenerator(style: .medium)

    override func triggerHapticFeedback(_ feedback: Feedback.Haptic) {
        guard DyslexicSettings.isHapticFeedbackEnabled else { return }
        let intensity = CGFloat(DyslexicSettings.hapticIntensity)
        impactGenerator.impactOccurred(intensity: intensity)
        impactGenerator.prepare()
    }
}
