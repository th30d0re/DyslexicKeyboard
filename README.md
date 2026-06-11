# OpenDyslexic Keyboard

An iOS keyboard extension that renders every key in the [OpenDyslexic](https://opendyslexic.org/) typeface — a font designed to improve readability for readers with dyslexia.

Built with [KeyboardKit](https://github.com/KeyboardKit/KeyboardKit) 9.9.1 and SwiftUI.

- **Repository:** [github.com/th30d0re/DyslexicKeyboard](https://github.com/th30d0re/DyslexicKeyboard)
- **Privacy Policy:** [th30d0re.github.io/DyslexicKeyboard/privacy-policy.html](https://th30d0re.github.io/DyslexicKeyboard/privacy-policy.html)

## Features

- Full QWERTY keyboard using OpenDyslexic Regular and Bold
- Optional word suggestions powered by Apple's `UITextChecker`
- Configurable haptic feedback on key press (requires Full Access)
- Companion app with setup instructions and font preview

## Requirements

- iOS 16.0+
- Xcode 15+
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (optional — run `xcodegen` after editing `project.yml`)

## Build

```bash
cd DyslexicKeyboard
xcodegen          # if using XcodeGen
open DyslexicKeyboard.xcodeproj
```

Select the **DyslexicKeyboard** scheme, choose a device or simulator, and run.

After installing, enable the keyboard under **Settings → General → Keyboard → Keyboards → Add New Keyboard → OpenDyslexic**.

## Licensing

This project contains components under different licenses:

| Component | License | Notes |
|-----------|---------|-------|
| App source code (`App/`, `Keyboard/`, `Shared/`) | [MIT](LICENSE) | Your contributions |
| OpenDyslexic font files (`Fonts/*.otf`) | [SIL Open Font License 1.1](Fonts/OFL.txt) | Copyright Abbie Gonzalez. Bundled unmodified. |
| [KeyboardKit](https://github.com/KeyboardKit/KeyboardKit) 9.9.1 | MIT | Daniel Saidi |

### OpenDyslexic attribution

The OpenDyslexic typeface is copyright Abbie Gonzalez and licensed under the SIL Open Font License 1.1. The font may be used, embedded, and redistributed with software including commercial App Store apps, provided the copyright notice and license text are included.

- Font website: https://opendyslexic.org
- Font source: https://github.com/antijingoist/opendyslexic
- License text: [Fonts/OFL.txt](Fonts/OFL.txt)

When redistributing this project, keep the `Fonts/` directory intact with `OFL.txt`. Do not relicense the font files under MIT or any license other than OFL.

## App Store notes

Privacy policy (required for keyboard extensions):

- **Hosted URL:** https://th30d0re.github.io/DyslexicKeyboard/privacy-policy.html
- Paste that URL into **App Store Connect → App Privacy → Privacy Policy URL**
- In-app access is under **Legal → Privacy Policy**

Also before submitting:

1. Explain why Full Access is requested (haptic feedback only — the keyboard works without it).
2. Avoid unverified medical claims about treating dyslexia.

Credits and the full OFL license text are under **Legal → Credits & Licenses** in the app.

## GitHub Pages

The site in `docs/` is published automatically from the `main` branch via GitHub Pages. After pushing, allow a minute or two for the first deploy.
