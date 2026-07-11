//
//  ContentView.swift
//  DyslexicKeyboard
//

import SwiftUI

struct ContentView: View {

    @State private var testText = ""
    @State private var hapticsEnabled = DyslexicSettings.isHapticFeedbackEnabled
    @State private var hapticIntensity = DyslexicSettings.hapticIntensity
    @State private var suggestionsEnabled = DyslexicSettings.isSuggestionToolbarEnabled
    @FocusState private var isTestFieldFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Dyboard installs a keyboard that uses the OpenDyslexic font, a typeface designed to increase readability for readers with dyslexia.")
                        .font(.custom(OpenDyslexicFont.regular, size: 14))
                } header: {
                    Text("About")
                        .font(.custom(OpenDyslexicFont.bold, size: 12))
                }

                Section {
                    step(1, "Open Settings")
                    step(2, "General → Keyboard → Keyboards")
                    step(3, "Add New Keyboard…")
                    step(4, "Select “Dyboard”")
                    step(5, "Turn on “Allow Full Access” (for vibration)")
                    Button {
                        openKeyboardSettings()
                    } label: {
                        Label {
                            Text("Open Settings")
                                .font(.custom(OpenDyslexicFont.regular, size: 14))
                        } icon: {
                            Image(systemName: "gear")
                        }
                    }
                } header: {
                    Text("Enable the keyboard")
                        .font(.custom(OpenDyslexicFont.bold, size: 12))
                }

                Section {
                    Toggle(isOn: $suggestionsEnabled) {
                        Text("Show word suggestions")
                            .font(.custom(OpenDyslexicFont.regular, size: 14))
                    }
                } header: {
                    Text("Suggestions")
                        .font(.custom(OpenDyslexicFont.bold, size: 12))
                } footer: {
                    Text("Shows spelling corrections and word completions above the keys. Turning this off removes the bar entirely. Takes effect the next time the keyboard opens.")
                        .font(.custom(OpenDyslexicFont.regular, size: 12))
                }
                .onChange(of: suggestionsEnabled) { newValue in
                    DyslexicSettings.isSuggestionToolbarEnabled = newValue
                }

                Section {
                    Toggle(isOn: $hapticsEnabled) {
                        Text("Vibrate on key press")
                            .font(.custom(OpenDyslexicFont.regular, size: 14))
                    }
                    if hapticsEnabled {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text("Intensity")
                                    .font(.custom(OpenDyslexicFont.regular, size: 14))
                                Spacer()
                                Text(hapticIntensity, format: .percent.precision(.fractionLength(0)))
                                    .font(.custom(OpenDyslexicFont.regular, size: 14))
                                    .foregroundStyle(.secondary)
                                    .monospacedDigit()
                            }
                            Slider(value: $hapticIntensity, in: 0.1...1.0, step: 0.05) {
                                Text("Intensity")
                                    .font(.custom(OpenDyslexicFont.regular, size: 14))
                            } minimumValueLabel: {
                                Image(systemName: "iphone.radiowaves.left.and.right")
                                    .font(.caption2)
                            } maximumValueLabel: {
                                Image(systemName: "iphone.radiowaves.left.and.right")
                                    .font(.body)
                            }
                        }
                    }
                } header: {
                    Text("Haptic feedback")
                        .font(.custom(OpenDyslexicFont.bold, size: 12))
                } footer: {
                    Text("Vibration requires “Allow Full Access” in Settings and only works on a real device. Slide and release to feel a preview.")
                        .font(.custom(OpenDyslexicFont.regular, size: 12))
                }
                .onChange(of: hapticsEnabled) { newValue in
                    DyslexicSettings.isHapticFeedbackEnabled = newValue
                }
                .onChange(of: hapticIntensity) { newValue in
                    DyslexicSettings.hapticIntensity = newValue
                    previewHaptic(intensity: newValue)
                }

                Section {
                    TextField("Tap here, then pick the keyboard with the globe key", text: $testText, axis: .vertical)
                        .font(.custom(OpenDyslexicFont.regular, size: 14))
                        .lineLimit(3...6)
                        .focused($isTestFieldFocused)
                        .accessibilityIdentifier("try-keyboard-field")
                } header: {
                    Text("Try it")
                        .font(.custom(OpenDyslexicFont.bold, size: 12))
                }

                Section {
                    Text("The quick brown fox jumps over the lazy dog")
                        .font(.custom(OpenDyslexicFont.regular, size: 14))
                    Text("The quick brown fox jumps over the lazy dog")
                        .font(.custom(OpenDyslexicFont.bold, size: 14))
                    Text("abcdefghijklmnopqrstuvwxyz 0123456789")
                        .font(.custom(OpenDyslexicFont.regular, size: 14))
                } header: {
                    Text("Font preview")
                        .font(.custom(OpenDyslexicFont.bold, size: 12))
                }

                Section {
                    NavigationLink {
                        PrivacyPolicyView()
                    } label: {
                        Label {
                            Text("Privacy Policy")
                                .font(.custom(OpenDyslexicFont.regular, size: 14))
                        } icon: {
                            Image(systemName: "hand.raised")
                        }
                    }
                    NavigationLink {
                        CreditsView()
                    } label: {
                        Label {
                            Text("Credits & Licenses")
                                .font(.custom(OpenDyslexicFont.regular, size: 14))
                        } icon: {
                            Image(systemName: "doc.text")
                        }
                    }
                } header: {
                    Text("Legal")
                        .font(.custom(OpenDyslexicFont.bold, size: 12))
                }
            }
            .navigationTitle("Dyboard")
            .scrollDismissesKeyboard(.immediately)
            // A plain (non-simultaneous) gesture loses to any
            // child interaction — the text field, toggles and
            // sliders keep their taps — so only taps on
            // passive content dismiss the keyboard.
            .gesture(TapGesture().onEnded { isTestFieldFocused = false })
        }
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text("\(number)")
                .font(.custom(OpenDyslexicFont.bold, size: 14))
                .foregroundStyle(.secondary)
            Text(text)
                .font(.custom(OpenDyslexicFont.regular, size: 14))
        }
    }

    private func openKeyboardSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }

    private func previewHaptic(intensity: Double) {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred(intensity: CGFloat(intensity))
    }
}

#Preview {
    ContentView()
}
