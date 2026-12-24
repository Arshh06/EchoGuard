import SwiftUI

@main
@MainActor
struct EchoGuardApp: App {
    @StateObject private var state = AppState()
    @StateObject private var data = LocalData()

    var body: some Scene {
        WindowGroup {
            AppRouter()
                .environmentObject(state)
                .environmentObject(data)
                .preferredColorScheme(.dark)
                .tint(CyberTheme.scan)
        }
    }
}
