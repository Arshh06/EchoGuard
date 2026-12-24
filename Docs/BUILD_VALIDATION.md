# Build validation

## Windows

Phase 1 contains Apple-platform source only. The Windows workspace has no Swift toolchain or Apple SDK. No iOS build, Swift typecheck, simulator run or device test was performed.

PowerShell checks verified the 15 Swift files, the single app entry point, the absence of merge-conflict markers and fatal-error stubs, all nine required documents and the README documentation links. XCTest cases were authored for preference persistence but require the Mac test setup below.

## Phase 0 and Phase 1 pre-Mac audit

- Reviewed each Swift file for imports, referenced types, property wrappers, actor isolation, navigation, state ownership, accessibility, feature styling and animation lifetime.
- Made the app entry point explicitly main-actor isolated and imported Combine directly in AppState for ObservableObject and Published. The artwork uses a finite transition and a synchronous Canvas with no repeating timer.
- Preserved tab stacks during onboarding replay. Onboarding page changes reset scroll position and request accessibility focus for the destination heading. Expanded the Skip hit area and removed decorative background hit testing.
- Reviewed the generated-template integration path, target separation and minimum iOS version. The Apple manifest and SDK checks remain pending. See [Mac setup](MAC_SETUP.md).
- Rechecked the source and documentation inventory, single app entry point, local Markdown links, and absence of a hand-authored manifest. A repository pattern scan found no common credential formats or absolute developer-home paths.

## Phase 2 Windows validation

- PowerShell compiled all 12 rule patterns with .NET Regex and checked one positive fixture per rule, neutral text, repeated urgency and the negation prefix. These checks do not exercise Swift's Foundation engine, URL detector or scoring.
- Checked the 22-file Swift inventory, Home's EchoScan destination, the sole app entry point, documentation links, and the absence of a generated manifest. Git reported no whitespace errors.
- Authored eight EchoScan XCTest cases. Swift compilation, XCTest, OCR, file providers and the visual grid remain unverified on Apple platforms.

## Remaining implementation audit on Windows

- Inspected source and configuration for state ownership, target membership, permissions, background transitions, audio and camera lifetimes, storage errors, destructive confirmations, and cross-module routes.
- Checked the 34 Swift source files, 16 XCTest declarations, single app entry point, removal of the module introduction placeholders and absence of a fabricated manifest.
- PowerShell verified the ten scenarios and ten lessons, distinct IDs, valid knowledge-check answer indices, lesson cross-links, reachability, termination and both outcomes per scenario.
- Parsed the privacy manifest as XML and checked its UserDefaults reason. Parsed the offline ML baseline script with the PowerShell parser. No training or metrics run occurred.
- No Swift build, XCTest, AVFoundation, VoiceOver, OCR or simulator/device session ran on Windows. Source review does not resolve SDK availability or hardware behaviour.

## End-to-end validation checklist

- [ ] Build in Xcode and launch on iPhone and iPad simulators.
- [ ] Walk through all four onboarding pages, skip and relaunch. Open a Learn topic, switch to Settings, replay onboarding and verify the Learn stack and tab selection are preserved.
- [ ] Run AppStateTests for onboarding completion, replay and preference persistence.
- [ ] Run ScamDetectionEngineTests in the iOS XCTest target. Confirm the synthetic link and Unicode fixtures behave as expected.
- [ ] In EchoScan, try typed input, explicit paste, photo and Files sources. Check selectable and image-only PDFs, UTF-8 and UTF-16 text, malformed files, locked PDFs and limits. Simulate missing provider access and a device-local photo in airplane mode.
- [ ] Cancel a scan or import and leave the screen while processing. Confirm cancelled work cannot populate the editor or open stale results. Verify back navigation, corrections, clear, matched spans, inert URLs and EchoAid guidance.
- [ ] Verify static grid coverage and contrast on onboarding, tabs, module screens, Settings and results with safe areas and multiple text sizes.
- [ ] Run IntegrationDomainTests. Confirm both resource catalogs load in the test host and the real playground. Verify local progress survives app relaunch.
- [ ] Accept and decline an EchoSIM call. Verify elapsed duration, both speech roles, mute, pause, resume, end, replay, transcript and lesson navigation. Leave an active call, switch apps, trigger an interruption and verify speech stops. Test voice availability in airplane mode. Recheck the ringtone separately if a verified asset becomes available.
- [ ] Complete a chat through each outcome. Check that first completion awards XP, replay cannot award it again, and preferences control audio and motion.
- [ ] Open each EchoAid guide. Check and uncheck steps, relaunch, create/edit/delete a private note, verify destructive dialogs and inspect locked-device file protection and backup exclusion. Confirm external links only open on tap.
- [ ] On device, exercise camera grant, denial, interruption, backgrounding, sheet dismissal and reopening. Check preview rotation, detected-region alignment, once-per-session results and torch shutdown. On a simulator without a camera, verify the unavailable state.
- [ ] Import a QR photo with no code, one code and multiple codes. Test manual entry and paste, non-web payloads, Unicode, embedded credentials and high-risk URL traits. Verify no decoded destination opens automatically.
- [ ] Open every Learn lesson, answer both correctly and incorrectly, and confirm explanation, completion, results history, XP levels, achievements and reset. Verify reset does not remove incident notes and note deletion does not change learning progress.
- [ ] Verify motion and haptic preferences on device, including system Reduce Motion.
- [ ] Inspect VoiceOver reading order and heading focus after Next and Back. At large Dynamic Type, scroll to the end of a long onboarding page, navigate and verify the next heading is in view. Check contrast and rotation.
- [ ] Run the local scan, camera, training, lesson and checklists in airplane mode using device-local inputs.
- [ ] Profile memory and energy on device and measure the final package size.
