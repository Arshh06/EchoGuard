import SwiftUI

@main
@MainActor
struct EchoGuardApp: App {
    @StateObject private var state = AppState()
    @StateObject private var data = LocalData()
    @StateObject private var incidents = IncidentStore()

    var body: some Scene {
        WindowGroup {
            AppRouter()
                .environmentObject(state)
                .environmentObject(data)
                .environmentObject(incidents)
                .preferredColorScheme(.dark)
                .tint(CyberTheme.scan)
        }
    }
}
