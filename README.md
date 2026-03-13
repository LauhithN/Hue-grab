# Hue Grab

Hue Grab is a focused iPhone SwiftUI MVP for turning photo aesthetics into practical color choices. Pick a photo from the library, extract five polished colors in seconds, and immediately see contrast-safe text recommendations that are ready to copy and use.

## App Overview

Hue Grab is designed for creators, indie builders, social designers, and UI hobbyists who want a fast bridge from inspiration to usable color decisions. The app keeps the flow simple:

- Choose one photo with `PhotosPicker`
- Extract exactly five on-device palette colors
- Tap any chip to copy its HEX value
- Review readable text/background combinations with WCAG-style contrast guidance
- Open a color detail sheet for HEX, RGB, and preview states
- Share a polished snapshot image for demos or collaboration

## Feature List

- Premium single-screen palette studio flow
- SwiftUI photo preview card with empty, loading, success, and error states
- Five extracted palette chips with copy feedback and haptics
- Readable pair cards showing best black/white text color per background
- Optional detail sheet with HEX, RGB, and text preview comparisons
- On-device share snapshot generation using `ImageRenderer`
- Local-only processing with no upload, no backend, no login, and no persistence

## Architecture

The app uses a lightweight, one-day MVP architecture:

- `PaletteViewModel` owns screen state, photo loading, copy feedback, and share presentation
- `ColorExtractionService` performs off-main-thread image sampling and palette generation
- `ContrastService` computes readable text pair recommendations
- `HapticService` centralizes tactile feedback
- `ShareService` creates a shareable snapshot and wraps `UIActivityViewController`
- Views stay modular and mostly presentation-focused

This keeps the project easy to reason about while avoiding unnecessary layers like persistence, networking, or feature modules.

## High-Level Color Extraction

Hue Grab uses a fast, fully on-device extraction pipeline:

1. The selected image is downsampled for preview and a smaller analysis pass.
2. The analysis image is sampled into RGB vectors.
3. A lightweight k-means style clustering pass groups visually dominant colors.
4. Near-duplicate colors are removed with a minimum distance threshold.
5. Histogram-based fallbacks and tonal expansion ensure exactly five distinct swatches.
6. The final colors are ordered for a pleasing display balance using hue and luminance.

The goal is practical, visually useful output instead of mathematically perfect clustering.

## Contrast Logic

Readable pairs are generated with the WCAG relative luminance formula:

- Each palette color is treated as a potential background
- Black and white text are both evaluated
- The stronger contrast ratio is selected
- A pair is marked `PASS` when it reaches a `4.5:1` contrast ratio for normal text

This keeps the experience immediate and understandable while producing usable guidance for common UI and content design scenarios.

## Build And Run

Requirements:

- Xcode 16 or newer
- iOS 17.0 or newer deployment target

Steps:

1. Open [HueGrab.xcodeproj](/Volumes/2TB%20EVO/projects/Hue-grab/HueGrab.xcodeproj)
2. Select the `HueGrab` scheme
3. Run on an iPhone simulator or connected iPhone
4. Pick a photo from the library and let the local palette analysis finish

If the Xcode project has not been generated yet, run:

```bash
xcodegen generate
```

## Intentionally Excluded In MVP

- User accounts or profile state
- History, favorites, or saved palettes
- iCloud sync or any backend service
- Camera capture
- Adjustable extraction controls or sliders
- Palette count customization
- Advanced export settings
- Ads, subscriptions, or analytics SDKs

## Privacy Note

Hue Grab processes images locally on-device. The selected photo is not uploaded to a server and no account is required.

## Legal Docs

- Privacy Policy: [HueGrab/Resources/Legal/PrivacyPolicy.md](/Volumes/2TB%20EVO/projects/Hue-grab/HueGrab/Resources/Legal/PrivacyPolicy.md)
- Terms of Use: [HueGrab/Resources/Legal/TermsOfUse.md](/Volumes/2TB%20EVO/projects/Hue-grab/HueGrab/Resources/Legal/TermsOfUse.md)
- App Store submission guidance: [docs/AppStoreSubmissionNotes.md](/Volumes/2TB%20EVO/projects/Hue-grab/docs/AppStoreSubmissionNotes.md)

The app also exposes the privacy policy and terms from the main screen so reviewers can access them directly during App Store review.

## V1.1 Roadmap

- Lock one or more colors before reshuffling
- Recent palettes for quick recall
- Export a dedicated swatch image layout
