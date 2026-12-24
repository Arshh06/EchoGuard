import SwiftUI

enum LearningProgress {
    static let milestones = [0, 40, 100, 200, 320]
    static let names = ["Cyber Rookie", "Threat Observer", "Scam Analyst", "Digital Defender", "Cyber Guardian"]

    static func level(for xp: Int) -> Int {
        milestones.lastIndex(where: { xp >= $0 }) ?? 0
    }
}

struct LearningSummary: View {
    @EnvironmentObject private var data: LocalData

    var body: some View {
        let level = LearningProgress.level(for: data.xp)
        GlassSurface {
            VStack(alignment: .leading, spacing: 8) {
                SectionHeader(title: LearningProgress.names[level])
                Text("\(data.xp) XP")
                if level + 1 < LearningProgress.milestones.count {
                    let next = LearningProgress.milestones[level + 1]
                    ProgressView(value: Double(data.xp), total: Double(next))
                        .accessibilityLabel("Progress to the next learning level")
                    Text("\(next - data.xp) XP to \(LearningProgress.names[level + 1])")
                        .font(CyberType.secondary)
                        .foregroundStyle(CyberTheme.secondary)
                }
            }
        }
    }
}
