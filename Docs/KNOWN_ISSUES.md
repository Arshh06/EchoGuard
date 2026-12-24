# Known issues and limits

- An Apple-generated Package.swift must be integrated on macOS. The source directory cannot be opened as a runnable app playground until then.
- SwiftUI compilation, simulator behavior, device haptics and accessibility remain unverified.
- The app assumes iOS 17 or later. Verify the generated template's target membership, Swift language and isolation settings, test host and resource handling in Xcode 26.3. See [Mac setup](MAC_SETUP.md).
- The Mac walkthrough must confirm that onboarding replay keeps tab history, that VoiceOver lands on the new heading and that large-text pages scroll to the top. The in-app motion toggle applies to custom effects. Native presentation follows system settings.
- The app privacy manifest for preferences needs to be configured and verified in the assembled build before distribution.
- EchoSIM, EchoAid and EchoAR retain their introduction screens. EchoScan links to focused EchoAid protective steps. The broader incident response module, simulations and QR tools belong to later phases.
- EchoScan needs device validation for Photos and Files, clipboard presentation, OCR, scanned and encrypted PDFs, cancellation and accessibility. Heuristic coverage and import limits are documented in [EchoScan implementation](ECHOSCAN.md).
- Learn provides topic navigation and original short introductions. Full lessons, source verification, knowledge checks and completion tracking belong to Phase 6.
- Progress shows a first-use empty state. XP, achievements and activity history need real learning actions before they appear.
- Voice settings, note deletion and learning resets will be wired when those features have data and behavior to manage.
- Call waveforms, scan overlays, checklists and achievement components will be added with the features that supply their state.
- Swift Student Challenge 2027 requirements and eligibility remain to be verified.
