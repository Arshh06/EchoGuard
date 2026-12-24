import SwiftUI

struct ProgressViewScreen: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var data: LocalData

    var body: some View {
        CyberPage {
            if let error = data.error { Text(error) }
            if data.records.isEmpty {
                EmptyStateView(title: "No completed activity",
                           detail: "Completed lessons and training will appear here as you build your skills.",
                               symbol: "chart.bar")
            } else {
                LearningSummary()
                SectionHeader(title: "Achievements")
                if data.records.contains(where: { $0.id.hasPrefix("lesson.") }) {
                    Label("First lesson complete", systemImage: "book.closed")
                }
                if data.records.contains(where: { $0.id.hasPrefix("scenario.") }) {
                    Label("First training complete", systemImage: "shield")
                }
                if data.xp >= 100 { Label("Scam Analyst", systemImage: "rosette") }
                if data.xp >= 320 { Label("Cyber Guardian", systemImage: "star.circle") }
                SectionHeader(title: "Activity history")
                ForEach(data.records.reversed()) { record in
                    GlassSurface {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(record.title).font(CyberType.module)
                            Text(record.date, style: .date)
                            Text(record.id.hasPrefix("lesson.") ? "Knowledge check: \(record.score)/1" : "Protective decisions: \(record.score)")
                            Text("+\(record.xp) XP").font(CyberType.secondary)
                        }
                    }
                }
            }
            Button("Explore learning topics") {
                state.selectionFeedback()
                state.selectedTab = .learn
            }
            .buttonStyle(CyberButtonStyle())
        }
        .navigationTitle("Progress")
    }
}
