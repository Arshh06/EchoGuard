# EchoGuard setup on macOS

## 1. Generate an Apple App Playground

1. Use Xcode 26.3 on macOS 15.6 or later. In Xcode Settings, install an iOS simulator runtime and create or select an iPhone and iPad simulator. Confirm the selected installation with `xcodebuild -version` and `xcrun swift --version`. [Xcode 26.3 release notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-26_3-release-notes)
2. Open Swift Playground on the Mac and choose **Create New App**. Save it as a separate scratch app playground. Open the generated `.swiftpm` directory in Xcode, choose its app scheme and an iPhone simulator, and build and run the untouched template. Save a copy of the template for comparison. [Create an app playground on Mac](https://support.apple.com/guide/playgrounds/create-an-app-playground-itc8710225d6/mac)
3. Inspect the generated `Package.swift`. Carry over the Apple-generated manifest and any required shared template metadata into the repository's existing `EchoGuard.swiftpm` directory. Retain the generated tools version, Apple application product type, and supported product and target declarations. Use EchoGuard as the display name and set an appropriate unique bundle identifier for device signing. Preserve the generated operating system floor if it is at least iOS 17. The current app relies on APIs available from iOS 17 and later. Review any generated device family settings for iPhone and iPad support.

## 2. Set source membership and the entry point

1. In the generated executable target, set its path to the package root if necessary. Set its source membership to `App`, `Core`, `DesignSystem` and `Features`, relative to that target path. Keep `Tests` outside the executable target's source membership and exclude that directory from root target discovery where necessary.
2. Verify the application product still points to the executable target by name. Keep `App/EchoGuardApp.swift` as the executable's sole entry point. Remove the template's starter Swift files from the EchoGuard target, including its generated `@main` app. If a starter Swift file is needed for reference, keep it in the scratch copy. A top-level `main.swift` must also stay outside the app target.
3. From the repository root, run `rg -n '@main' EchoGuard.swiftpm --glob '*.swift'`. Expect one declaration in `App/EchoGuardApp.swift`. Open the repository copy in Xcode, select its app scheme and build for iPhone. Review the build log for duplicate entry points, unhandled files and concurrency diagnostics. Run on iPad next.

## 3. Configure resources

Phase 1 draws its artwork in SwiftUI and has no feature resource directory. Retain any asset catalog or icon setting referenced by the generated application product. Confirm that Xcode recognizes and builds it.

When real resources are added, put them under `EchoGuard.swiftpm/Resources` and declare them on the owning target. Use `.process` for assets that should be processed and `.copy` for resources that need to retain directory structure. Keep resource paths relative to the target and look up package resources through that target's `Bundle.module` accessor. Xcode generates it only for a target that includes resources. Check the simulator build before relying on a resource path. [Bundling resources with a Swift package](https://developer.apple.com/documentation/xcode/bundling-resources-with-a-swift-package)

Before distribution, configure and inspect the final app's `PrivacyInfo.xcprivacy`. EchoGuard uses UserDefaults for preferences accessible to the app, which corresponds to reason `CA92.1` under `NSPrivacyAccessedAPICategoryUserDefaults`. Use the generated package's supported app resource configuration and confirm the manifest appears in the built product. Check the archive's privacy report where applicable. [Apple privacy manifest guidance](https://developer.apple.com/documentation/technotes/tn3183-adding-required-reason-api-entries-to-your-privacy-manifest) · [Required reason API list](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitypereasons)

## 4. Configure and run XCTest

1. If the generated app package supports an iOS XCTest target, add a test target with path `Tests` and a dependency on the executable module. Use the module name shown in the app target's build settings for the test file's `@testable import`. Adjust the existing import if the module name differs from `EchoGuard`.
2. In Xcode, open **Product → Scheme → Edit Scheme → Test**, add the test target, select an iPhone simulator and run **Product → Test**. Confirm that Xcode discovers both cases in `AppStateTests`.
3. If the package scheme cannot host the tests, create a local iOS App validation project in Xcode with a Unit Testing Bundle. Use the same minimum iOS version. Add references to the four production source directories with app target membership, and replace the generated starter app with `EchoGuardApp.swift`. Add `AppStateTests.swift` with test target membership only. Set the test bundle's host to the validation app, use its actual module name in the import, and run its scheme with Debug testability enabled. Use relative references if you keep the harness alongside the repository. Validate the real playground separately.
4. Record the toolchain, run destination, compilation diagnostics and actual XCTest results in [BUILD_VALIDATION.md](BUILD_VALIDATION.md). Complete its simulator and physical-device checks.
