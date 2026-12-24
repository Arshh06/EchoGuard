import Foundation
import Combine

enum LocalContent {
    static var bundle: Bundle {
        #if SWIFT_PACKAGE
        Bundle.module
        #else
        Bundle.main
        #endif
    }

    static func load<T: Decodable>(_ name: String, as type: T.Type) throws -> T {
        guard let url = bundle.url(forResource: name, withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode(type, from: Data(contentsOf: url))
    }
}

struct LearningRecord: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let xp: Int
    let score: Int
    let date: Date
}

@MainActor
final class LocalData: ObservableObject {
    @Published private(set) var records: [LearningRecord] = []
    @Published private(set) var error: String?
    private let url: URL

    init() {
        let support = URL.applicationSupportDirectory.appending(path: "EchoGuard", directoryHint: .isDirectory)
        url = support.appending(path: "learning.json")
        do {
            records = try JSONDecoder().decode([LearningRecord].self, from: Data(contentsOf: url))
        } catch let error as CocoaError where error.code == .fileReadNoSuchFile {
            records = []
        } catch {
            self.error = "Learning progress could not be read. Unlock the device and reopen the app."
        }
    }

    var xp: Int { records.reduce(0) { $0 + $1.xp } }

    func record(id: String, title: String, xp: Int, score: Int) {
        guard error == nil, !records.contains(where: { $0.id == id }) else { return }
        save(records + [LearningRecord(id: id, title: title, xp: xp, score: score, date: .now)])
    }

    func reset() { save([]) }

    private func save(_ updated: [LearningRecord]) {
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try JSONEncoder().encode(updated).write(to: url, options: .atomic)
            records = updated
            error = nil
        } catch {
            self.error = "Learning progress could not be saved."
        }
    }
}
