import SwiftUI

struct LearnView: View {
    private let catalog = Result { try LocalContent.load("Lessons", as: [SafetyLesson].self) }

    var body: some View {
        CyberPage {
            SectionHeader(title: "Digital safety lessons")
            switch catalog {
            case .success(let lessons):
                ForEach(lessons) { lesson in
                    NavigationLink {
                        LessonDestination(id: lesson.id)
                    } label: {
                        GlassSurface {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(lesson.title).font(CyberType.module)
                                Text(lesson.objective).foregroundStyle(CyberTheme.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            case .failure:
                EmptyStateView(title: "Lessons could not load", detail: "Reopen Learn or reinstall the app if the issue continues.", symbol: "book")
            }
        }
        .navigationTitle("Learn")
    }
}
