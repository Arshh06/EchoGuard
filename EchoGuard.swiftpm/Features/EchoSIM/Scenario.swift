import Foundation

struct Scenario: Codable, Identifiable {
    struct Node: Codable, Identifiable {
        let id: String
        let line: String
        let choices: [Choice]
    }

    struct Choice: Codable {
        let label: String
        let next: String
        let feedback: String
        let safe: Bool
    }

    let id: String
    let title: String
    let difficulty: String
    let mode: String
    let caller: String
    let lesson: String
    let advice: String
    let nodes: [Node]

    func validate() throws {
        let ids = Set(nodes.map(\.id))
        guard ids.count == nodes.count, ids.contains("start") else { throw CocoaError(.fileReadCorruptFile) }
        var visited = Set<String>()
        var ancestors = Set<String>()
        func visit(_ id: String) throws {
            guard !ancestors.contains(id), let node = nodes.first(where: { $0.id == id }) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            guard visited.insert(id).inserted else { return }
            ancestors.insert(id)
            defer { ancestors.remove(id) }
            for choice in node.choices { try visit(choice.next) }
        }
        try visit("start")
        guard visited == ids else { throw CocoaError(.fileReadCorruptFile) }
    }
}

struct ScenarioRun {
    private let scenario: Scenario
    private(set) var node: Scenario.Node
    private(set) var transcript: [String]
    private(set) var safeChoices = 0

    init(_ scenario: Scenario) throws {
        try scenario.validate()
        guard let start = scenario.nodes.first(where: { $0.id == "start" }) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.scenario = scenario
        node = start
        transcript = [start.line]
    }

    var completed: Bool { node.choices.isEmpty }

    mutating func choose(_ index: Int) -> Scenario.Choice? {
        guard node.choices.indices.contains(index) else { return nil }
        let choice = node.choices[index]
        guard let next = scenario.nodes.first(where: { $0.id == choice.next }) else { return nil }
        if choice.safe { safeChoices += 1 }
        node = next
        transcript += ["You: " + choice.label, "Echo Assistant: " + choice.feedback, next.line]
        return choice
    }
}
