//
//  DyslexicAutocompleteService.swift
//  DyslexicKeys
//

import KeyboardKit
import UIKit

/// A lightweight autocomplete service backed by Apple's
/// UITextChecker spell-check engine.
///
/// The open-source KeyboardKit tier only ships a disabled
/// autocomplete service, so this provides real suggestions:
/// the current word, an autocorrect guess when the word is
/// misspelled, and dictionary completions.
final class DyslexicAutocompleteService: AutocompleteService {

    var locale: Locale = .init(identifier: "en_US")

    private let checker = UITextChecker()
    private var ignored: Set<String> = []

    private var checkerLanguage: String {
        locale.identifier.replacingOccurrences(of: "-", with: "_")
    }

    func autocomplete(_ text: String) async throws -> Autocomplete.ServiceResult {
        let word = currentWord(in: text)
        guard !word.isEmpty else {
            return .init(inputText: text, suggestions: [])
        }
        var suggestions: [Autocomplete.Suggestion] = []
        let range = NSRange(location: 0, length: word.utf16.count)
        let language = checkerLanguage

        let misspelled = checker.rangeOfMisspelledWord(
            in: word, range: range, startingAt: 0, wrap: false, language: language
        )
        if misspelled.location != NSNotFound {
            let guesses = checker.guesses(forWordRange: range, in: word, language: language) ?? []
            if let best = guesses.first(where: { !ignored.contains($0.lowercased()) }) {
                suggestions.append(.init(text: best, type: .autocorrect))
            }
            // Keep the literal word so the user can reject the correction.
            suggestions.append(.init(text: word, type: .unknown))
        } else {
            suggestions.append(.init(text: word))
        }

        let completions = checker.completions(forPartialWordRange: range, in: word, language: language) ?? []
        for completion in completions {
            if suggestions.count >= 3 { break }
            let lowered = completion.lowercased()
            if lowered == word.lowercased() { continue }
            if ignored.contains(lowered) { continue }
            if suggestions.contains(where: { $0.text.lowercased() == lowered }) { continue }
            // Match the user's capitalization so "Hel" completes to "Hello".
            let cased = word.first?.isUppercase == true
                ? completion.prefix(1).uppercased() + completion.dropFirst()
                : completion
            suggestions.append(.init(text: cased))
        }
        return .init(inputText: text, suggestions: suggestions)
    }

    /// The word currently being typed (after the last space
    /// or newline in the pre-cursor text).
    private func currentWord(in text: String) -> String {
        let separators = CharacterSet.whitespacesAndNewlines
        guard let last = text.components(separatedBy: separators).last else { return "" }
        return last.trimmingCharacters(in: .punctuationCharacters)
    }

    // MARK: - Word learning

    var canIgnoreWords: Bool { true }
    var canLearnWords: Bool { true }
    var ignoredWords: [String] { Array(ignored) }
    var learnedWords: [String] { [] }

    func hasIgnoredWord(_ word: String) -> Bool { ignored.contains(word.lowercased()) }
    func hasLearnedWord(_ word: String) -> Bool { UITextChecker.hasLearnedWord(word) }
    func ignoreWord(_ word: String) { ignored.insert(word.lowercased()) }
    func learnWord(_ word: String) { UITextChecker.learnWord(word) }
    func removeIgnoredWord(_ word: String) { ignored.remove(word.lowercased()) }
    func unlearnWord(_ word: String) { UITextChecker.unlearnWord(word) }
}
