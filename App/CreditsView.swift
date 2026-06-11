//
//  CreditsView.swift
//  DyslexicKeyboard
//

import SwiftUI

struct CreditsView: View {

    var body: some View {
        List {
            Section {
                Text("OpenDyslexic is a typeface designed to increase readability for readers with dyslexia. This app bundles the unmodified OpenDyslexic font files under the SIL Open Font License.")
                    .font(.custom(OpenDyslexicFont.regular, size: 15))
            } header: {
                Text("OpenDyslexic")
            }

            Section {
                LabeledContent("Author") {
                    Text("Abbie Gonzalez")
                }
                if let url = URL(string: "https://opendyslexic.org") {
                    Link(destination: url) {
                        Label("opendyslexic.org", systemImage: "link")
                    }
                }
                NavigationLink("SIL Open Font License 1.1") {
                    LicenseTextView(
                        title: "SIL Open Font License 1.1",
                        resourceName: "OFL",
                        resourceExtension: "txt"
                    )
                }
            }

            Section {
                Text("KeyboardKit 9.9.1 — Copyright (c) Daniel Saidi. Licensed under the MIT License.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if let url = URL(string: "https://github.com/KeyboardKit/KeyboardKit") {
                    Link(destination: url) {
                        Label("github.com/KeyboardKit/KeyboardKit", systemImage: "link")
                    }
                }
            } header: {
                Text("KeyboardKit")
            }

            Section {
                Text("The application source code in this repository is licensed under the MIT License. See LICENSE in the project root.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } header: {
                Text("This app")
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
                .font(.system(.footnote, design: .monospaced))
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
