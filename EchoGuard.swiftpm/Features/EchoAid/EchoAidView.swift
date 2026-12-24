import Combine
import SwiftUI

@MainActor
final class IncidentStore: ObservableObject {
    @Published private(set) var archive = IncidentArchive()
    @Published private(set) var error: String?
    private let url = URL.applicationSupportDirectory.appending(path: "EchoGuard/private-incidents/incident.json")
    private var loaded = false

    func load() {
        guard !loaded else { return }
        do {
            archive = try JSONDecoder().decode(IncidentArchive.self, from: Data(contentsOf: url))
            loaded = true
            error = nil
        } catch let failure as CocoaError where failure.code == .fileReadNoSuchFile {
            loaded = true
            error = nil
        } catch { self.error = "Private records could not be opened. Unlock the device and try again." }
    }

    @discardableResult
    func update(_ change: (inout IncidentArchive) -> Void) -> Bool {
        load()
        guard loaded else { return false }
        var next = archive
        change(&next)
        do {
            var directory = url.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            var resources = URLResourceValues()
            resources.isExcludedFromBackup = true
            try directory.setResourceValues(resources)
            try JSONEncoder().encode(next).write(to: url, options: [.atomic, .completeFileProtection])
            archive = next
            error = nil
            return true
        } catch {
            self.error = "Private changes could not be saved."
            return false
        }
    }
}

struct EchoAidView: View {
    @EnvironmentObject private var store: IncidentStore
    @State private var editing: IncidentNote?

    var body: some View {
        CyberPage(illumination: CyberTheme.aid) {
            SectionHeader(title: "Respond to a digital incident")
            ForEach(IncidentGuide.allCases) { guide in
                NavigationLink(guide.rawValue) { IncidentGuideView(guide: guide) }
                    .buttonStyle(CyberButtonStyle(primary: false))
            }
            SectionHeader(title: "Private incident notes")
            if let error = store.error { Text(error); Button("Retry", action: store.load) }
            Button("New incident note") { editing = IncidentNote() }
                .buttonStyle(CyberButtonStyle())
            ForEach(store.archive.notes) { note in
                Button(note.title) { editing = note }.privacySensitive()
            }
            IndiaReporting()
        }
        .navigationTitle("EchoAid")
        .onAppear(perform: store.load)
        .sheet(item: $editing) { note in
            NavigationStack { IncidentEditor(note: note) }
        }
    }
}

struct IncidentGuideView: View {
    let guide: IncidentGuide
    @EnvironmentObject private var store: IncidentStore

    var body: some View {
        CyberPage(illumination: CyberTheme.aid) {
            SectionHeader(title: "Immediate checklist")
            ForEach(guide.steps.indices, id: \.self) { index in
                Toggle(guide.steps[index], isOn: Binding(
                    get: { store.archive.checked[guide.rawValue]?.contains(index) == true },
                    set: { checked in
                        store.update { archive in
                            var steps = Set(archive.checked[guide.rawValue] ?? [])
                            if checked { steps.insert(index) } else { steps.remove(index) }
                            archive.checked[guide.rawValue] = steps.sorted()
                        }
                    }
                ))
                .frame(minHeight: 44)
            }
            if let error = store.error { Text(error); Button("Retry", action: store.load) }
            SectionHeader(title: "Preserve evidence")
            Text("Save relevant dates, screenshots, usernames and transaction references in a secure place. Avoid recording passwords, verification codes or full card numbers.")
            SectionHeader(title: "Follow up")
            Text("Keep your report reference. Review unexpected transactions and sign-ins. Verify any follow-up independently.")
            IndiaReporting()
        }
        .navigationTitle(guide.rawValue)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: store.load)
    }
}

struct IndiaReporting: View {
    var body: some View {
        GlassSurface(accent: CyberTheme.aid) {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Official reporting in India")
                Text("For financial cyber fraud, the Ministry of Home Affairs lists the helpline 1930. Dialling requires telephone service.")
                if let portal = URL(string: "https://cybercrime.gov.in/") {
                    Link("National Cyber Crime Reporting Portal", destination: portal)
                        .frame(minHeight: 44)
                }
                if let ceir = URL(string: "https://www.ceir.gov.in/") {
                    Link("Sanchar Saathi handset blocking", destination: ceir)
                        .frame(minHeight: 44)
                }
                Text("Official websites require an internet connection.")
                    .font(CyberType.secondary)
            }
        }
    }
}

private struct IncidentEditor: View {
    @EnvironmentObject private var store: IncidentStore
    @Environment(\.dismiss) private var dismiss
    @State var note: IncidentNote
    @State private var deleting = false

    var body: some View {
        CyberPage(illumination: CyberTheme.aid) {
            Text("Keep account secrets and full card numbers out of your notes.")
            TextField("Incident title", text: $note.title).textFieldStyle(.roundedBorder)
            DatePicker("Incident date", selection: $note.date, displayedComponents: .date)
            Picker("Incident category", selection: $note.category) {
                ForEach(IncidentGuide.allCases) { Text($0.rawValue).tag($0) }
            }
            TextField("Description", text: $note.description, axis: .vertical).textFieldStyle(.roundedBorder)
            TextField("Actions taken", text: $note.actions, axis: .vertical).textFieldStyle(.roundedBorder)
            TextField("Follow-up notes", text: $note.followUp, axis: .vertical).textFieldStyle(.roundedBorder)
            if let error = store.error { Text(error) }
            Button("Save note") {
                if store.update({ archive in
                    if let index = archive.notes.firstIndex(where: { $0.id == note.id }) {
                        archive.notes[index] = note
                    } else {
                        archive.notes.append(note)
                    }
                }) { dismiss() }
            }
            .buttonStyle(CyberButtonStyle())
            .disabled(note.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if store.archive.notes.contains(where: { $0.id == note.id }) {
                Button("Delete note", role: .destructive) { deleting = true }
            }
        }
        .privacySensitive()
        .navigationTitle("Incident note")
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        .confirmationDialog("Delete this incident note?", isPresented: $deleting, titleVisibility: .visible) {
            Button("Delete note", role: .destructive) {
                if store.update({ $0.notes.removeAll { $0.id == note.id } }) { dismiss() }
            }
        }
    }
}
