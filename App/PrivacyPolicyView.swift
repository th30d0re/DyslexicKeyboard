//
//  PrivacyPolicyView.swift
//  DyslexicKeyboard
//

import SwiftUI

struct PrivacyPolicyView: View {

    /// Hosted privacy policy for App Store Connect and in-app link.
    private static let hostedPolicyURL: URL? = URL(
        string: "https://th30d0re.github.io/DyslexicKeyboard/privacy-policy.html"
    )

    var body: some View {
        List {
            Section {
                Text("OpenDyslexic Keyboard does not collect, store, or transmit your personal data. Everything runs on your device.")
                    .font(.custom(OpenDyslexicFont.regular, size: 15))
            }

            Section {
                policyRow(
                    title: "No keystroke logging",
                    detail: "The keyboard does not record what you type. Characters are sent only to the app you are typing in, using standard iOS keyboard behavior."
                )
                policyRow(
                    title: "No network access",
                    detail: "The app and keyboard extension do not connect to the internet. Nothing you type is uploaded to a server."
                )
                policyRow(
                    title: "No analytics or advertising",
                    detail: "There are no analytics SDKs, trackers, or ads."
                )
            } header: {
                Text("What we do not do")
            }

            Section {
                policyRow(
                    title: "Keyboard settings",
                    detail: "Your preferences — haptic feedback on/off, haptic intensity, and whether word suggestions are shown — are saved locally on your device using Apple's App Group storage. They are shared only between this app and its keyboard extension."
                )
                policyRow(
                    title: "Word suggestions",
                    detail: "When suggestions are enabled, spelling checks and completions use Apple's on-device UITextChecker. Processing stays on your iPhone or iPad."
                )
            } header: {
                Text("Data stored on your device")
            }

            Section {
                policyRow(
                    title: "Why it is optional",
                    detail: "The keyboard works without Full Access. You can type normally even if Full Access is turned off."
                )
                policyRow(
                    title: "What it enables",
                    detail: "Full Access is requested only so key presses can trigger haptic vibration. It is not used to read, log, or transmit your typing."
                )
            } header: {
                Text("Allow Full Access")
            } footer: {
                Text("You can enable or disable Full Access at any time in Settings → General → Keyboard → Keyboards → OpenDyslexic.")
            }

            Section {
                policyRow(
                    title: "Third parties",
                    detail: "We do not share data with third parties because we do not collect data."
                )
                policyRow(
                    title: "Children",
                    detail: "The app does not knowingly collect personal information from anyone, including children under 13."
                )
                policyRow(
                    title: "Changes",
                    detail: "If this policy changes, the updated text will appear in this app and on the hosted policy page linked below."
                )
            } header: {
                Text("Other")
            }

            Section {
                LabeledContent("Developer") {
                    Text("Emmanuel")
                }
                LabeledContent("Contact") {
                    Text("Via the App Store listing")
                        .foregroundStyle(.secondary)
                }
                if let url = Self.hostedPolicyURL {
                    Link(destination: url) {
                        Label("View hosted policy", systemImage: "safari")
                    }
                }
            } header: {
                Text("Contact")
            }
        }
        .navigationTitle("Privacy Policy")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func policyRow(title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.custom(OpenDyslexicFont.bold, size: 15))
            Text(detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }
}

#Preview {
    NavigationStack {
        PrivacyPolicyView()
    }
}
