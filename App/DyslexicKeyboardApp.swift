//
//  DyslexicKeyboardApp.swift
//  DyslexicKeyboard
//

import SwiftUI

@main
struct DyslexicKeyboardApp: App {

    init() {
        OpenDyslexicFont.registerAll()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
