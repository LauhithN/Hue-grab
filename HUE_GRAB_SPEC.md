# Hue Grab — Build Spec (Codex Memory Anchor)

## Product
**Name:** Hue Grab
**Type:** iPhone SwiftUI micro-utility (aesthetic utility)

## Core Promise
Extract a premium 5-color palette from a photo instantly, with one-tap HEX copy and readable contrast-safe pair suggestions.

## Hard Constraints (Do Not Violate)
- SwiftUI only
- iPhone only
- 1–2 screens max
- No login/signup
- No backend / API / cloud sync
- No database / persistence required for MVP
- No ads / subscriptions
- No unnecessary permissions
- On-device processing only
- Must be finishable in one day

## Scope (MVP)
### Screen 1: Palette Studio
- Photo picker (library only)
- Photo preview card
- 5 extracted color chips
- Tap chip → copy HEX + haptic + toast
- Readable pairs section with pass/fail badges
- Actions: New Photo, Shuffle (visual reorder), Share snapshot

### Screen 2 (Optional): Color Detail Sheet
- Large swatch
- HEX + RGB
- Copy HEX / RGB

- Mini text-on-bg readability preview

## Out of Scope
- Camera capture
- History/saved palettes
- User settings page
- Palette count selector
- Advanced editor controls
- Third-party dependencies

## Architecture
- MVVM-lite (simple, minimal)
- Local transient state only

### Suggested File Tree
text
HueGrab/
HueGrabApp.swift
ContentView.swift
Models/
PaletteColor.swift
ReadablePair.swift
ViewModels/
PaletteViewModel.swift
Views/
PaletteStudioView.swift
PhotoCardView.swift
ColorChipView.swift
ReadablePairCardView.swift
ColorDetailSheetView.swift
EmptyStateView.swift
CopyToastView.swift
Services/
ColorExtractionService.swift
ContrastService.swift
HapticService.swift
ShareService.swift
Utilities/
Color+Hex.swift
Color+Luminance.swift
UIImage+Downsample.swift
Constants.swift
Assets.xcassets
README.md
## Technical Rules
- Downsample image before extraction
- Extract exactly 5 distinct dominant colors
- De-duplicate near-identical colors
- WCAG contrast ratio function for readability cards
- Keep all heavy work off main thread
- Handle failures gracefully (retry state)

## UX/Visual Rules
- Premium first frame (not blank)
- Elegant spacing + typography hierarchy
- Subtle spring animation for chip reveal
- No gimmicky effects
- Smooth, tactile interactions

## Done Criteria
- Builds and runs clean in Xcode
- Core flow works in <15 sec demo
- UI looks polished enough for App Store screenshots
- No non-MVP feature creep

## If Behind Schedule, Cut In This Order
1. Color detail sheet
2. Shuffle button
3. Share snapshot
4. Fancy micro-animations (keep only essential transitions)
