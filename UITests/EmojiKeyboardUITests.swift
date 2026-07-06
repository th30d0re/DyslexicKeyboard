//
//  EmojiKeyboardUITests.swift
//  DyslexicKeyboardUITests
//

import XCTest

/// End-to-end test for the custom emoji keyboard.
///
/// Enables the OpenDyslexic keyboard through the Settings
/// app on first run (writing AppleKeyboards defaults is not
/// honored by the keyboard daemon), then switches to it via
/// the globe key and exercises the emoji keyboard.
final class EmojiKeyboardUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testEmojiKeyOpensEmojiKeyboardAndInsertsEmoji() throws {
        ensureKeyboardIsEnabled()

        let app = XCUIApplication()
        app.launch()

        // The try-it field is below the fold in a lazy List,
        // so scroll until it enters the hierarchy. A vertical
        // -axis TextField can surface as a text view, so match
        // the identifier on any element type.
        let field = app.descendants(matching: .any)["try-keyboard-field"].firstMatch
        var scrolls = 0
        while !field.exists, scrolls < 6 {
            app.swipeUp()
            scrolls += 1
        }
        XCTAssertTrue(field.waitForExistence(timeout: 5), "Try-it text field should exist")
        field.tap()

        // The system keyboard may be active first; cycle
        // through keyboards with the globe key until the
        // OpenDyslexic keyboard (with its emoji key) shows.
        let emojiKey = element(in: app, labeled: "Keyboard Type - emojis")
        var switches = 0
        while !emojiKey.waitForExistence(timeout: 3), switches < 4 {
            let globe = app.descendants(matching: .any)
                .matching(NSPredicate(format: "label BEGINSWITH[c] 'next keyboard'"))
                .firstMatch
            XCTAssertTrue(globe.exists, "No globe key to switch keyboards with")
            globe.tap()
            switches += 1
        }
        XCTAssertTrue(emojiKey.exists, "The emoji key should be in the keyboard bottom row")
        attachScreenshot(named: "1-keyboard-with-emoji-key")
        emojiKey.tap()

        let abcKey = element(in: app, labeled: "ABC")
        XCTAssertTrue(
            abcKey.waitForExistence(timeout: 5),
            "The emoji keyboard should open, with an ABC return key"
        )
        attachScreenshot(named: "2-emoji-keyboard")

        let smiley = element(in: app, labeled: "😀")
        XCTAssertTrue(smiley.waitForExistence(timeout: 5), "The smileys grid should be shown")
        smiley.tap()

        let value = field.value as? String ?? ""
        XCTAssertTrue(value.contains("😀"), "The tapped emoji should be inserted, got: \(value)")
        attachScreenshot(named: "3-emoji-inserted")

        abcKey.tap()
        // The hidden alphabetic keys stay in the hierarchy
        // underneath the emoji overlay, so asserting on them
        // would pass even if ABC did nothing. The ABC key is
        // unique to the emoji menu and unmounts with it, so
        // its disappearance proves the switch happened. (The
        // tapped emoji can't be used here: it reappears as an
        // autocomplete suggestion on the alphabetic keyboard.)
        waitForDisappearance(of: abcKey, timeout: 5)
        XCTAssertFalse(abcKey.exists, "ABC should close the emoji keyboard")
        XCTAssertTrue(
            element(in: app, labeled: "space").waitForExistence(timeout: 5),
            "ABC should return to the alphabetic keyboard"
        )
        attachScreenshot(named: "4-back-to-alphabetic")

        // Type a word and make sure suggestions show up in
        // the toolbar (rendered in the OpenDyslexic font).
        for key in ["space", "h", "e", "l"] {
            let keyElement = element(in: app, labeledCaseInsensitive: key)
            XCTAssertTrue(keyElement.waitForExistence(timeout: 3), "Key '\(key)' should exist")
            keyElement.tap()
        }
        let suggestion = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH[c] 'hel'"))
            .firstMatch
        XCTAssertTrue(
            suggestion.waitForExistence(timeout: 5),
            "The toolbar should suggest completions for 'hel'"
        )
        attachScreenshot(named: "5-suggestion-toolbar")

        // Tapping passive content outside the field should
        // dismiss the keyboard.
        let keyboard = app.keyboards.firstMatch
        app.staticTexts["Try it"].firstMatch.tap()
        waitForDisappearance(of: keyboard, timeout: 5)
        XCTAssertFalse(keyboard.exists, "Tapping outside the field should dismiss the keyboard")
        attachScreenshot(named: "6-keyboard-dismissed")
    }

    private func waitForDisappearance(of element: XCUIElement, timeout: TimeInterval) {
        let gone = NSPredicate(format: "exists == false")
        let expectation = XCTNSPredicateExpectation(predicate: gone, object: element)
        _ = XCTWaiter.wait(for: [expectation], timeout: timeout)
    }

    /// Enable the OpenDyslexic keyboard in Settings →
    /// General → Keyboard → Keyboards if it is not already
    /// in the enabled-keyboards list.
    @MainActor
    private func ensureKeyboardIsEnabled() {
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        settings.launch()

        tapRow(in: settings, labelStartingWith: "General")
        tapRow(in: settings, labelStartingWith: "Keyboard")
        tapRow(in: settings, labelStartingWith: "Keyboards")

        let installed = settings.cells
            .matching(NSPredicate(format: "label CONTAINS 'OpenDyslexic'"))
            .firstMatch
        if !installed.waitForExistence(timeout: 2) {
            tapRow(in: settings, labelStartingWith: "Add New Keyboard")
            tapRow(in: settings, labelStartingWith: "OpenDyslexic")
        }
        settings.terminate()
    }

    /// Tap a settings row by label prefix. Rows surface as
    /// buttons (iOS 26 Settings) or cells (legacy screens);
    /// static texts are never matched so navigation-bar
    /// titles with the same text can't be hit by mistake.
    @MainActor
    private func tapRow(in app: XCUIApplication, labelStartingWith prefix: String) {
        let predicate = NSPredicate(format: "label BEGINSWITH %@", prefix)
        let button = app.buttons.matching(predicate).firstMatch
        let cell = app.cells.matching(predicate).firstMatch
        // Search down the list first, then back up in case
        // the screen restored an old scroll position.
        for swipe in 0 ..< 10 {
            if button.waitForExistence(timeout: 2) { return button.tap() }
            if cell.exists { return cell.tap() }
            if swipe < 4 { app.swipeUp() } else { app.swipeDown() }
        }
        XCTFail("Settings row '\(prefix)' should exist")
    }

    private func element(in app: XCUIApplication, labeled label: String) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", label))
            .firstMatch
    }

    private func element(in app: XCUIApplication, labeledCaseInsensitive label: String) -> XCUIElement {
        app.descendants(matching: .any)
            .matching(NSPredicate(format: "label ==[c] %@", label))
            .firstMatch
    }

    private func attachScreenshot(named name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
