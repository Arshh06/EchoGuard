import AVFoundation
import SwiftUI

struct DataAndVoiceSettings: View {
    @EnvironmentObject private var data: LocalData
    @EnvironmentObject private var incidents: IncidentStore
    @AppStorage("voiceFeedback") private var voiceFeedback = true
    @AppStorage("callerVoice") private var callerVoice = ""
    @AppStorage("assistantVoice") private var assistantVoice = ""
    @AppStorage("speechRate") private var speechRate = 0.48
    @State private var resetProgress = false
    @State private var deleteNotes = false
    private let voices = AVSpeechSynthesisVoice.speechVoices()
        .filter { $0.language.hasPrefix("en") }
        .sorted { ($0.name, $0.language) < ($1.name, $1.language) }

    var body: some View {
        CyberPage {
            SectionHeader(title: "Training audio")
            Toggle("Voice feedback and call alert", isOn: $voiceFeedback)
            voicePicker("Caller voice", selection: $callerVoice)
            voicePicker("Echo Assistant voice", selection: $assistantVoice)
            Slider(value: $speechRate, in: 0.35...0.58, step: 0.01) { Text("Speech rate") }
            Text("Speech rate: \(speechRate.formatted(.number.precision(.fractionLength(2))))")
                .font(CyberType.secondary)
            SectionHeader(title: "Local data")
            Text("EchoGuard stores learning progress, preferences, checklists and private notes locally. It keeps no scan history.")
            Button("Reset learning progress", role: .destructive) { resetProgress = true }
            Button("Delete all incident notes", role: .destructive) { deleteNotes = true }
            if let error = data.error { Text(error) }
            if let error = incidents.error { Text(error) }
            SectionHeader(title: "Acknowledgements")
            Text("Uses native Apple accessibility and system voices. The educational content is original and references official reporting services.")
        }
        .navigationTitle("Audio and local data")
        .confirmationDialog("Permanently reset learning progress?", isPresented: $resetProgress) {
            Button("Reset progress", role: .destructive, action: data.reset)
        }
        .confirmationDialog("Permanently delete all incident notes?", isPresented: $deleteNotes) {
            Button("Delete notes", role: .destructive) { incidents.update { $0.notes.removeAll() } }
        }
    }

    private func voicePicker(_ label: String, selection: Binding<String>) -> some View {
        Picker(label, selection: selection) {
            Text("System default").tag("")
            if !selection.wrappedValue.isEmpty, !voices.contains(where: { $0.identifier == selection.wrappedValue }) {
                Text("Previously selected voice is unavailable").tag(selection.wrappedValue)
            }
            ForEach(voices, id: \.identifier) { voice in
                Text(voice.name + " · " + voice.language).tag(voice.identifier)
            }
        }
    }
}
