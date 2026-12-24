import SwiftUI

struct SafetyLesson: Codable, Identifiable {
    let id: String
    let title: String
    let objective: String
    let body: String
    let advice: String
    let prompt: String
    let choices: [String]
    let answer: Int
    let explanation: String
}

struct LessonDestination: View {
    let id: String

    var body: some View {
        if let lessons = try? LocalContent.load("Lessons", as: [SafetyLesson].self),
           let lesson = lessons.first(where: { $0.id == id }),
           lesson.choices.indices.contains(lesson.answer) {
            LessonCheck(lesson: lesson)
        } else {
            CyberPage {
                EmptyStateView(title: "Lesson could not load", detail: "Return to Learn and try opening the lesson again.", symbol: "book")
            }
        }
    }
}

private struct LessonCheck: View {
    let lesson: SafetyLesson
    @EnvironmentObject private var data: LocalData
    @State private var choice: Int?
    @State private var finished = false

    var body: some View {
        CyberPage {
            SectionHeader(title: "Learning objective")
            Text(lesson.objective)
            GlassSurface { Text(lesson.body) }
            SectionHeader(title: "Put it into practice")
            Text(lesson.advice)
            SectionHeader(title: "Knowledge check")
            Text(lesson.prompt)
            ForEach(lesson.choices.indices, id: \.self) { index in
                Button(lesson.choices[index]) { choice = index }
                    .buttonStyle(CyberButtonStyle(primary: choice == index))
                    .accessibilityAddTraits(choice == index ? .isSelected : [])
                    .disabled(finished)
            }
            if let choice {
                Label(choice == lesson.answer ? "Correct" : "Review the explanation",
                      systemImage: choice == lesson.answer ? "checkmark.circle" : "info.circle")
                Text(lesson.explanation)
                if let error = data.error { Text(error) }
                if finished {
                    Label("Lesson completed", systemImage: "checkmark.seal")
                } else {
                    Button("Complete lesson") {
                        data.record(id: "lesson." + lesson.id, title: lesson.title, xp: 15, score: choice == lesson.answer ? 1 : 0)
                        finished = data.records.contains { $0.id == "lesson." + lesson.id }
                    }
                    .buttonStyle(CyberButtonStyle())
                }
            }
        }
        .navigationTitle(lesson.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
