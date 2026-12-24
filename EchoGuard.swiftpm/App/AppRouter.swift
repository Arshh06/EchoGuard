import SwiftUI

struct AppRouter: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    var body: some View {
        Group {
            if state.showsOnboarding {
                OnboardingView()
            } else {
                AdaptiveNavigationContainer(selection: $state.selectedTab)
                    .fullScreenCover(isPresented: isReplayingOnboarding) {
                        OnboardingView()
                    }
            }
        }
        .animation(systemReduceMotion || state.reducedMotion ? nil : .easeInOut(duration: 0.25),
                   value: state.showsOnboarding)
    }

    private var isReplayingOnboarding: Binding<Bool> {
        Binding(
            get: { state.replaysOnboarding },
            set: { presented in
                if !presented && state.replaysOnboarding {
                    state.finishOnboarding()
                }
            }
        )
    }
}

struct AdaptiveNavigationContainer: View {
    @Binding var selection: AppState.Tab

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack { HomeView() }
                .tabItem { Label("Home", systemImage: "house") }
                .tag(AppState.Tab.home)
            NavigationStack { LearnView() }
                .tabItem { Label("Learn", systemImage: "book") }
                .tag(AppState.Tab.learn)
            NavigationStack { ProgressViewScreen() }
                .tabItem { Label("Progress", systemImage: "chart.bar.xaxis") }
                .tag(AppState.Tab.progress)
            NavigationStack { SettingsView() }
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag(AppState.Tab.settings)
        }
    }
}
