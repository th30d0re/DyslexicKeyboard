//
//  DyslexicKeyboardApp.swift
//  DyslexicKeyboard
//

import SwiftUI
import UIKit

@main
struct DyslexicKeyboardApp: App {

    init() {
        OpenDyslexicFont.registerAll()
        applyOpenDyslexicNavigationBarFonts()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }

    /// Applies OpenDyslexic to navigation bar titles so every
    /// screen in the app uses the typeface consistently.
    private func applyOpenDyslexicNavigationBarFonts() {
        let appearance = UINavigationBar.appearance()
        if let titleFont = UIFont(name: OpenDyslexicFont.regular, size: 16) {
            appearance.titleTextAttributes = [.font: titleFont]
        }
        if let largeTitleFont = UIFont(name: OpenDyslexicFont.regular, size: 32) {
            appearance.largeTitleTextAttributes = [.font: largeTitleFont]
        }
    }
}
