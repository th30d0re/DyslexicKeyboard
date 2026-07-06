# Roadmap

Feature plans for the OpenDyslexic Keyboard beyond the initial release.

## 1. Emoji keyboard — ✅ shipped

An emoji key in the bottom row (next to "123"/globe) that opens a custom emoji
picker. The open-source KeyboardKit tier only ships an empty placeholder emoji
keyboard, so this is implemented in-repo:

- `Keyboard/DyslexicEmojiKeyboard.swift` — category grid + recents, ABC return
  key, backspace, built on the emoji data layer KeyboardKit vendors from EmojiKit.
- `Keyboard/DyslexicLayoutService.swift` — inserts the emoji key after the
  globe key; without this the key only appears on simulators, because the
  default layout drops it whenever the input-mode switch key is required.

Follow-ups: long-press skin-tone callouts, emoji search
(`EmojiCategory.search(query:)` already exists in the vendored EmojiKit),
long-press repeat on the emoji keyboard's backspace.

## 2. Advanced text prediction

Goal: real next-word prediction and dyslexia-aware correction, beyond the
current `UITextChecker` completions — eventually powered by a small on-device
language model that can be personalized to how the user writes.

Phased plan:

### Phase 1 — statistical prediction (no ML runtime)
- Bundle an n-gram / word-frequency model (e.g. trimmed unigram+bigram tables)
  and blend its ranking with the existing `UITextChecker` output in
  `DyslexicAutocompleteService`.
- Add dyslexia-specific confusion rules (b/d, transpositions, phonetic
  misspellings) so corrections handle the errors dyslexic writers actually make,
  which `UITextChecker` often misses.
- Keyboard extensions have a tight memory budget (~60–70 MB); tables must be
  memory-mapped, not loaded.

### Phase 2 — small on-device LM
- A small quantized LM (Core ML) for next-word inference in the extension.
  Candidates: distilled/quantized tiny transformer trained for next-word
  prediction; must fit the extension memory budget, so likely ≤30 MB weights.
- Run inference asynchronously per keystroke with a debounce; fall back to
  Phase 1 tables when the model can't keep up.

### Phase 3 — personalization
- **Opt-in word logging**: record the user's typed words/phrases on-device
  (App Group storage, never leaves the device; off by default; clear-all
  button in the app; excluded from secure text fields — the system already
  never runs custom keyboards in password fields).
- The log feeds a per-user frequency layer that re-ranks predictions ("learns
  the way you think").

### Phase 4 — train on your own writing (companion app)
- A "Train your keyboard" screen in the companion app: paste pages of your own
  text / writing samples.
- Fine-tune or adapt the small LM on-device in the *app* (no extension memory
  limits there): LoRA-style adapters or embedding/frequency adaptation, saved
  to the App Group so the extension picks up the personalized weights.
- Lets the model match personal vocabulary, phrasing, and recurring spelling
  patterns for better correction.

## 3. Dictation

iOS does not give keyboard extensions microphone access — even with Full
Access, audio input APIs are unavailable in the extension process. The viable
pattern (used by KeyboardKit Pro and other keyboards):

1. Dictation key on the keyboard deep-links to the companion app
   (`opendyslexic://dictation`).
2. The app records and transcribes using the Speech framework
   (`SFSpeechRecognizer`, on-device where supported).
3. The transcript is written to App Group storage and the user returns to the
   host app; the keyboard inserts the pending transcript when it reopens.

The open-source KeyboardKit tier ships the `Dictation` context/settings types
this flow needs; the service implementation is Pro-only, so ours would be
written in-repo like the emoji keyboard was.

Requires: `NSMicrophoneUsageDescription` + `NSSpeechRecognitionUsageDescription`
in the app, an App Group round-trip, and careful UX for the app-switch bounce.
