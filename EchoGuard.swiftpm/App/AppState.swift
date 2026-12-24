import Combine
import UIKit

@MainActor
final class AppState: ObservableObject {
    enum Tab: Hashable {
        case home, learn, progress, settings
    }

    private let preferences: PreferencesStore

    @Published var selectedTab: Tab = .home
    @Published private(set) var showsOnboarding: Bool
    @Published private(set) var replaysOnboarding = false
    @Published var reducedMotion: Bool {
        didSet { preferences.set(reducedMotion, forKey: "reducedMotion") }
    }
    @Published var hapticsEnabled: Bool {
        didSet { preferences.set(hapticsEnabled, forKey: "hapticsEnabled") }
    }

    init(preferences: PreferencesStore = LocalPreferences()) {
        self.preferences = preferences
        showsOnboarding = !(preferences.bool(forKey: "onboardingComplete") ?? false)
        reducedMotion = preferences.bool(forKey: "reducedMotion") ?? false
        hapticsEnabled = preferences.bool(forKey: "hapticsEnabled") ?? true
    }

    func finishOnboarding() {
        if replaysOnboarding {
            replaysOnboarding = false
            return
        }
        preferences.set(true, forKey: "onboardingComplete")
        showsOnboarding = false
    }

    func replayOnboarding() {
        guard !showsOnboarding else { return }
        replaysOnboarding = true
    }

    func selectionFeedback() {
        guard hapticsEnabled else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
