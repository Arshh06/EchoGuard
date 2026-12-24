import Foundation
import XCTest
@testable import EchoGuard

final class IntegrationDomainTests: XCTestCase {
    func testBundledScenarioAndLessonIntegrity() throws {
        let scenarios = try LocalContent.load("Scenarios", as: [Scenario].self)
        let lessons = try LocalContent.load("Lessons", as: [SafetyLesson].self)
        XCTAssertEqual(scenarios.count, 10)
        XCTAssertEqual(lessons.count, 10)
        XCTAssertEqual(Set(scenarios.map(\.id)).count, scenarios.count)
        XCTAssertEqual(Set(lessons.map(\.id)).count, lessons.count)
        let lessonIDs = Set(lessons.map(\.id))
        for scenario in scenarios {
            try scenario.validate()
            XCTAssertTrue(lessonIDs.contains(scenario.lesson))
        }
        XCTAssertTrue(lessons.allSatisfy { $0.choices.indices.contains($0.answer) })
    }

    func testTrainingChoicesReachDistinctOutcomes() throws {
        let scenario = try XCTUnwrap(LocalContent.load("Scenarios", as: [Scenario].self).first)
        var protective = try ScenarioRun(scenario)
        XCTAssertNil(protective.choose(-1))
        XCTAssertEqual(protective.choose(0)?.safe, true)
        XCTAssertTrue(protective.completed)
        XCTAssertEqual(protective.node.id, "safe")
        XCTAssertEqual(protective.safeChoices, 1)

        var pressured = try ScenarioRun(scenario)
        XCTAssertEqual(pressured.choose(1)?.safe, false)
        XCTAssertFalse(pressured.completed)
        XCTAssertEqual(pressured.choose(1)?.safe, false)
        XCTAssertEqual(pressured.node.id, "risk")
        XCTAssertTrue(pressured.completed)
        XCTAssertEqual(pressured.safeChoices, 0)
    }

    func testQRPureTextAndStructuralWarnings() {
        XCTAssertNil(QRInspection.assess("hello").host)
        XCTAssertNil(QRInspection.assess("mailto:training@example.org").host)
        let address = QRInspection.assess("http://192.0.2.1:8080/")
        XCTAssertEqual(address.host, "192.0.2.1")
        XCTAssertEqual(address.findings.count, 3)
        XCTAssertTrue(QRInspection.assess("https://paypal.example.org/").findings.contains { $0.contains("subdomain") })
    }

    func testIncidentArchiveRoundTrip() throws {
        let archive = IncidentArchive(notes: [IncidentNote(title: "Synthetic fixture")],
                                      checked: [IncidentGuide.phishing.rawValue: [1]])
        let restored = try JSONDecoder().decode(IncidentArchive.self, from: JSONEncoder().encode(archive))
        XCTAssertEqual(restored.notes.first?.title, "Synthetic fixture")
        XCTAssertEqual(restored.checked[IncidentGuide.phishing.rawValue], [1])
    }

    func testProgressMilestoneEdges() {
        XCTAssertEqual(LearningProgress.level(for: 0), 0)
        XCTAssertEqual(LearningProgress.level(for: 39), 0)
        XCTAssertEqual(LearningProgress.level(for: 40), 1)
        XCTAssertEqual(LearningProgress.level(for: 319), 3)
        XCTAssertEqual(LearningProgress.level(for: 320), 4)
    }

    @MainActor
    func testProgressPersistsAndOnlyAwardsOnce() throws {
        let directory = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appending(path: "learning.json")
        let store = LocalData(url: file)
        store.record(id: "lesson.fixture", title: "Fixture", xp: 15, score: 1)
        store.record(id: "lesson.fixture", title: "Fixture replay", xp: 15, score: 0)
        let restored = LocalData(url: file)
        XCTAssertEqual(restored.xp, 15)
        XCTAssertEqual(restored.records.map(\.score), [1])
        restored.reset()
        XCTAssertTrue(LocalData(url: file).records.isEmpty)
    }
}
