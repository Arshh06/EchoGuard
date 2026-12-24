# Privacy and security

The current shell uses local UserDefaults for onboarding, motion and haptic preferences. It does not collect scan inputs, incident notes or training results. It requires no account, performs no network requests and requests no sensitive permissions.

Keep future analysis inputs in memory by default. Bound imported file processing, isolate heavy work from the main actor, and release security-scoped access after use. Never log imported text or open decoded destinations automatically. Use protected local storage for incident notes and provide an explicit deletion path. Verify file protection and backup behavior on device before release.
