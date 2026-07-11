//
//  CreditsView.swift
//  DyslexicKeyboard
//

import SwiftUI

struct CreditsView: View {

    var body: some View {
        List {
            Section {
                Text("OpenDyslexic is a typeface designed to increase readability for readers with dyslexia. Dyboard bundles the unmodified OpenDyslexic font files under the SIL Open Font License.")
                    .font(.custom(OpenDyslexicFont.regular, size: 14))
            } header: {
                Text("OpenDyslexic")
                    .font(.custom(OpenDyslexicFont.bold, size: 12))
            }

            Section {
                LabeledContent {
                    Text("Abbie Gonzalez")
                        .font(.custom(OpenDyslexicFont.regular, size: 14))
                } label: {
                    Text("Author")
                        .font(.custom(OpenDyslexicFont.regular, size: 14))
                }
                if let url = URL(string: "https://opendyslexic.org") {
                    Link(destination: url) {
                        Label {
                            Text("opendyslexic.org")
                                .font(.custom(OpenDyslexicFont.regular, size: 14))
                        } icon: {
                            Image(systemName: "link")
                        }
                    }
                }
                NavigationLink {
                    LicenseTextView(
                        title: "SIL Open Font License 1.1",
                        resourceName: "OFL",
                        resourceExtension: "txt"
                    )
                } label: {
                    Text("SIL Open Font License 1.1")
                        .font(.custom(OpenDyslexicFont.regular, size: 14))
                }
            }

            Section {
                Text("KeyboardKit 9.9.1 — Copyright (c) Daniel Saidi. Licensed under the MIT License.")
                    .font(.custom(OpenDyslexicFont.regular, size: 12))
                    .foregroundStyle(.secondary)
                if let url = URL(string: "https://github.com/KeyboardKit/KeyboardKit") {
                    Link(destination: url) {
                        Label {
                            Text("github.com/KeyboardKit/KeyboardKit")
                                .font(.custom(OpenDyslexicFont.regular, size: 14))
                        } icon: {
                            Image(systemName: "link")
                        }
                    }
                }
            } header: {
                Text("KeyboardKit")
                    .font(.custom(OpenDyslexicFont.bold, size: 12))
            }

            Section {
                Text("Dyboard's source code is licensed under the MIT License. See LICENSE in the project root.")
                    .font(.custom(OpenDyslexicFont.regular, size: 12))
                    .foregroundStyle(.secondary)
            } header: {
                Text("Dyboard")
                    .font(.custom(OpenDyslexicFont.bold, size: 12))
            }
        }
        .navigationTitle("Credits & Licenses")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct LicenseTextView: View {

    let title: String
    let resourceName: String
    let resourceExtension: String

    @State private var licenseText = ""

    var body: some View {
        ScrollView {
            Text(licenseText)
                .font(.custom(OpenDyslexicFont.regular, size: 12))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .textSelection(.enabled)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard licenseText.isEmpty else { return }
            if let url = Bundle.main.url(forResource: resourceName, withExtension: resourceExtension),
               let text = try? String(contentsOf: url, encoding: .utf8) {
                licenseText = text
            } else {
                licenseText = "License file not found in app bundle."
            }
        }
    }
}

#Preview {
    NavigationStack {
        CreditsView()
    }
}
