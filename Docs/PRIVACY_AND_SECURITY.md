# Privacy and security

The shell uses local UserDefaults for onboarding, motion and haptic preferences. EchoScan processes the text, photo or file selected by the user in memory and offers explicit clearing. It creates no scan history, requires no account and makes no network requests. A system picker or file provider may retrieve cloud-backed content on the user's behalf. See [EchoScan implementation](ECHOSCAN.md).

Import processing is bounded and EchoScan releases security-scoped access after use. EchoAR requests video access when opening its camera and leaves decoded payloads in memory. The app does not turn those payloads into links. IncidentStore writes notes and checklist state atomically with complete file protection and excludes its directory from backup. Settings provides confirmed deletion. Verify file protection and backup behaviour on device before release.
