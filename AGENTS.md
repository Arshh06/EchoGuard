# EchoGuard development guide

Build a native, accessible digital safety companion for scam recognition, training, incident response and QR inspection. Work only inside this repository. Windows is for source development. Validate Apple builds on macOS with Xcode 26.3, then the intended Xcode 27 toolchain.

Read this file, the architecture notes and known issues before editing. Work through authorized phases in order. Inspect the existing code, state the plan and blockers, then implement, run available checks and update the roadmap, build log, AI log and known issues. Keep major milestones in separate local commits.

- Use feature-first SwiftUI and MVVM. Keep view coordination on the main actor and expensive imports and analysis cancellable. Use Codable for bundled content and protocol injection where it improves testing.
- Follow the Cyber Guardian semantic palette and native typography. Use SF Rounded for branding, semantic Dynamic Type styles for content and monospaced styles for technical data. Support VoiceOver, Reduce Motion, large text and alternatives to audio and camera.
- EchoScan assesses supplied text and documents locally. EchoSIM uses clearly introduced fictional branching training. EchoAid gives verified guidance and protects private notes. EchoAR inspects QR content and destinations without fetching them.
- Keep core features offline, account-free and free of tracking. Request permissions in context. Persist only opt-in sensitive data with file protection. Use UserDefaults for small preferences. Do not log sensitive inputs or open suspicious destinations automatically.
- Use descriptive Swift, explicit errors and reusable components. Test actual behavior with synthetic inputs. Verify the app playground against an Apple-generated template on macOS.
- Never fabricate threat results, user activity, model files, accuracy, test results or submission compliance. Report unfinished features and unverified platform behavior in Docs.
