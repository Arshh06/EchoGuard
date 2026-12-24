# Architecture

EchoGuardApp owns a main-actor AppState and injects it into the view tree. AppRouter presents onboarding on first launch and a native tab shell afterward. Onboarding replay uses a cover above the tab shell so the existing navigation stacks retain their identity. Each tab has its own NavigationStack. The dashboard can select Learn or open a module within Home. The dashboard grid adapts to available width and accessibility text sizes.

AppState persists onboarding, haptic and motion preferences through a small protocol-backed UserDefaults adapter. Progress has an explicit empty state in this milestone. Lesson and scenario records will use a separate local store once those features can produce real activity.

Features own their screens. The design system contains semantic colors, typography and reusable SwiftUI components. Future feature view models will coordinate imports, processing and domain engines. OCR, document extraction, voice and camera lifecycle belong in feature services. Keep input in memory by default and persist opted-in sensitive records in protected application storage.

EchoScan separates main-actor screen state in EchoScanModel from extraction and analysis in ScanWorker. The standalone engine returns a value-type assessment with evidence ranges, URL observations and protective actions. The feature controls when to launch work, discard cancelled output and replace the editable input. See [EchoScan implementation](ECHOSCAN.md).
