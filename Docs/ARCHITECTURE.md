# Architecture

EchoGuardApp owns a main-actor AppState and injects it into the view tree. AppRouter presents onboarding on first launch and a native tab shell afterward. Onboarding replay uses a cover above the tab shell so the existing navigation stacks retain their identity. Each tab has its own NavigationStack. The dashboard can select Learn or open a module within Home. The dashboard grid adapts to available width and accessibility text sizes.

AppState persists onboarding, haptic and motion preferences through a small protocol-backed UserDefaults adapter. LocalData owns the atomic learning record. IncidentStore separately manages protected and backup-excluded notes and checklist data.

Features own their screens. The design system contains semantic colors, typography and reusable SwiftUI components. EchoSIM uses a validated acyclic scenario graph and on-device speech. EchoAR owns the camera session on a serial queue and a separate actor performs image QR recognition. EchoScan and EchoAR reuse ScanURLStructure. LocalContent loads module resources for the playground and main-bundle resources for the validation target.

EchoScan separates main-actor screen state in EchoScanModel from extraction and analysis in ScanWorker. The standalone engine returns a value-type assessment with evidence ranges, URL observations and protective actions. The feature controls when to launch work, discard cancelled output and replace the editable input. See [EchoScan implementation](ECHOSCAN.md).
