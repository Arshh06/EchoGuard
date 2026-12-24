# Known issues and limits

- Apple compilation, XCTest, simulator and device behaviour remain unverified. Integrate an actual Apple-generated manifest and add the camera usage message before running EchoAR. Follow [Mac setup](MAC_SETUP.md).
- The Sound export could not be saved on this host. EchoSIM supports a bundled TrainingRing.wav when available. Incoming calls currently have visual feedback and use system speech after acceptance. System voice availability varies; no microphone feature is included.
- Confirm camera orientation, preview-to-QR region alignment, torch and camera interruption recovery on iPhone and iPad. The scanner uses a camera overlay and reports the first accepted live code per session.
- The English heuristic and structural checks have no live destination lookup. URL analysis does not resolve a public suffix list or detect every lookalike. EchoScan import limits and PDF coverage are in [EchoScan implementation](ECHOSCAN.md).
- Training, holdout evaluation and Core ML conversion require a reviewed corpus. [Model evaluation](MODEL_EVALUATION.md)
- Confirm protected storage and backup exclusion, VoiceOver focus, large Dynamic Type, motion preferences and app lifecycle on device.
- The configured GitHub remote is public. The new commits remain local. A private remote needs separate configuration.
- The final packaged app, required disclosures and the user's eligibility still need review under the official submission rules.
