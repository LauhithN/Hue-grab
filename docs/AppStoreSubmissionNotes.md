# Hue Grab App Store Submission Notes

Updated: March 13, 2026

This note is tailored to the current Hue Grab codebase and is intended to reduce avoidable App Store review issues. It does not guarantee approval, because final review decisions always remain with Apple.

## What This Build Does

- Uses Apple's system `PhotosPicker` for user-selected images.
- Processes the selected image locally on-device.
- Generates color palettes, contrast guidance, and optional share snapshots locally.
- Lets the user copy HEX and RGB values to the system clipboard.
- Does not include accounts, analytics SDKs, ads, backend APIs, or cloud sync in the current codebase.

## Best App Store Connect Settings For This Build

### Privacy Policy URL

Apple's App Store Connect help says every app must provide a privacy policy URL. Publish the privacy policy in a stable public HTTPS location before submission.

Recommended source file:

- `HueGrab/Resources/Legal/PrivacyPolicy.md`

### App Privacy

Based on the current codebase, the best fit is likely Apple's option for apps that do not collect data from the app, as long as the release build still has no analytics, crash SDKs, ads, login, cloud sync, or other off-device data collection.

Re-check this before submission if you add:

- analytics or crash reporting
- account creation or sign-in
- a backend or API calls
- support chat, email capture, or forms
- ad SDKs or attribution tools

### License Agreement

Apple's documentation says the standard App Store EULA applies unless you provide a custom license agreement. For this MVP, the safest choice is usually to keep Apple's standard EULA in App Store Connect unless you have a real business need for custom legal terms.

The bundled `TermsOfUse.md` is still useful:

- as an in-app legal page reviewers can open easily
- as a support-site or repository legal page
- as supplemental usage terms that do not require replacing Apple's standard EULA

Recommended source file:

- `HueGrab/Resources/Legal/TermsOfUse.md`

## Review-Readiness Notes

- Hue Grab now exposes both the Privacy Policy and Terms of Use from the main screen so reviewers can reach them without leaving the app.
- Keep the legal text aligned with the shipped behavior. If you later add data collection, storage, or third-party SDKs, update the legal docs and App Store Connect metadata before release.
- Because the app writes copied color values to the clipboard and can share generated images, the privacy policy explains those user-initiated actions clearly.

## Apple References

- App Store Review Guidelines: <https://developer.apple.com/app-store/review/guidelines/>
- App Privacy details in App Store Connect: <https://developer.apple.com/help/app-store-connect/manage-app-privacy/app-privacy-details/>
- Privacy policy requirement in App Store Connect: <https://developer.apple.com/help/app-store-connect/reference/required-localizable-and-editable-properties/>
- Standard and custom license agreement guidance: <https://developer.apple.com/help/app-store-connect/manage-app-information/provide-a-custom-license-agreement/>
