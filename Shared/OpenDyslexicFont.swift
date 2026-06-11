//
//  OpenDyslexicFont.swift
//  DyslexicKeyboard
//
//  Shared between the app and the keyboard extension.
//

import CoreText
import Foundation

/// Registers the bundled OpenDyslexic font files with the
/// current process and exposes their PostScript names.
///
/// Keyboard extensions don't reliably pick up `UIAppFonts`,
/// so the extension registers the fonts programmatically at
/// launch via CoreText instead.
enum OpenDyslexicFont {

    static let regular = "OpenDyslexic-Regular"
    static let bold = "OpenDyslexic-Bold"
    static let italic = "OpenDyslexic-Italic"
    static let boldItalic = "OpenDyslexic-Bold-Italic"

    private static let fileNames = [regular, bold, italic, boldItalic]

    private static var isRegistered = false

    /// Register every bundled OpenDyslexic font with this
    /// process. Safe to call multiple times.
    static func registerAll() {
        guard !isRegistered else { return }
        isRegistered = true
        for name in fileNames {
            guard let url = Bundle.main.url(forResource: name, withExtension: "otf") else {
                NSLog("OpenDyslexicFont: missing font resource \(name).otf")
                continue
            }
            var error: Unmanaged<CFError>?
            let success = CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
            if !success, let error = error?.takeRetainedValue() {
                let code = CFErrorGetCode(error)
                // 105 = already registered, which is fine.
                if code != CTFontManagerError.alreadyRegistered.rawValue {
                    NSLog("OpenDyslexicFont: failed to register \(name): \(error)")
                }
            }
        }
    }
}
