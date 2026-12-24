# Privacy and security

The shell uses local UserDefaults for onboarding, motion and haptic preferences. EchoScan processes the text, photo or file selected by the user in memory and offers explicit clearing. It creates no scan history, requires no account and makes no network requests. A system picker or file provider may retrieve cloud-backed content on the user's behalf. See [EchoScan implementation](ECHOSCAN.md).

Keep future analysis inputs in memory by default. Bound imported file processing, isolate heavy work from the main actor, and release security-scoped access after use. Never log imported text or open decoded destinations automatically. Use protected local storage for incident notes and provide an explicit deletion path. Verify file protection and backup behavior on device before release.
