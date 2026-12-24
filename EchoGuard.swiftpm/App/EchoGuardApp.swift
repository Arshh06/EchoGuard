import SwiftUI

@main
@MainActor
struct EchoGuardApp: App {
    @StateObject private var state = AppState()

    var body: some Scene {
        WindowGroup {
            AppRouter()
                .environmentObject(state)
                .preferredColorScheme(.dark)
                .tint(CyberTheme.scan)
        }
    }
}
