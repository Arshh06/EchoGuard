import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        Form {
            Section("Interaction") {
                Toggle("Haptic feedback", isOn: $state.hapticsEnabled)
                Toggle(isOn: $state.reducedMotion) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Reduce app motion")
                        Text("System Reduce Motion also applies.")
                            .font(CyberType.caption)
                            .foregroundStyle(CyberTheme.secondary)
                    }
                }
            }

            Section("EchoGuard") {
                Button("Replay onboarding", action: state.replayOnboarding)
                NavigationLink("Audio and local data") { DataAndVoiceSettings() }
                NavigationLink("Privacy and local data") {
                    infoPage(title: "Privacy and local data", contents: [
                        "EchoGuard requires no account and uses no tracking.",
                        "Scan inputs are held in memory. Progress, preferences and incident records are stored locally. Incident notes are protected and excluded from backup."
                    ])
                }
                NavigationLink("About EchoGuard") {
                    infoPage(title: "About EchoGuard", contents: [
                        "Stay Alert. Stay Safer.",
                        "EchoGuard helps people recognise suspicious communications and make more informed digital safety decisions."
                    ])
                }
            }
            .listRowBackground(CyberTheme.surface)
        }
        .scrollContentBackground(.hidden)
        .background { CyberBackground() }
        .navigationTitle("Settings")
    }

    private func infoPage(title: String, contents: [String]) -> some View {
        CyberPage {
            GlassSurface {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(contents, id: \.self) { paragraph in
                        Text(paragraph)
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
