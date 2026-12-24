import SwiftUI

struct ProgressViewScreen: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        CyberPage {
            EmptyStateView(title: "No completed activity",
                           detail: "Completed lessons and training will appear here as you build your skills.",
                           symbol: "chart.bar")
            Button("Explore learning topics") {
                state.selectionFeedback()
                state.selectedTab = .learn
            }
            .buttonStyle(CyberButtonStyle())
        }
        .navigationTitle("Progress")
    }
}
