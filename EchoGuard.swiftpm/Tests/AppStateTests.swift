import Foundation
import XCTest
@testable import EchoGuard

final class AppStateTests: XCTestCase {
    @MainActor
    func testOnboardingCompletionPersistsAndReplayIsTemporary() throws {
        let suite = "EchoGuardTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = LocalPreferences(defaults: defaults)

        let state = AppState(preferences: preferences)
        XCTAssertTrue(state.showsOnboarding)
        state.finishOnboarding()
        XCTAssertFalse(state.showsOnboarding)

        let relaunched = AppState(preferences: preferences)
        XCTAssertFalse(relaunched.showsOnboarding)
        relaunched.selectedTab = .settings
        relaunched.replayOnboarding()
        XCTAssertTrue(relaunched.replaysOnboarding)
        XCTAssertFalse(relaunched.showsOnboarding)
        XCTAssertFalse(AppState(preferences: preferences).showsOnboarding)
        relaunched.finishOnboarding()
        XCTAssertFalse(relaunched.replaysOnboarding)
        XCTAssertEqual(relaunched.selectedTab, .settings)
    }

    @MainActor
    func testInteractionPreferencesSurviveRelaunch() throws {
        let suite = "EchoGuardTests.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = LocalPreferences(defaults: defaults)

        let state = AppState(preferences: preferences)
        XCTAssertFalse(state.reducedMotion)
        XCTAssertTrue(state.hapticsEnabled)
        state.reducedMotion = true
        state.hapticsEnabled = false

        let relaunched = AppState(preferences: preferences)
        XCTAssertTrue(relaunched.reducedMotion)
        XCTAssertFalse(relaunched.hapticsEnabled)
    }
}
