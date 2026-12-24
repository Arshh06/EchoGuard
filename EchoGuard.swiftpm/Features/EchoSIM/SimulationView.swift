import AVFoundation
import Combine
import SwiftUI

@MainActor
final class TrainingAudio: ObservableObject {
    private let speaker = AVSpeechSynthesizer()
    private var ringtone: AVAudioPlayer?

    func ring() {
        guard let url = LocalContent.bundle.url(forResource: "TrainingRing", withExtension: "wav") else { return }
        ringtone = try? AVAudioPlayer(contentsOf: url)
        ringtone?.numberOfLoops = 2
        ringtone?.play()
    }

    func endRing() {
        ringtone?.stop()
        ringtone = nil
    }

    func speak(_ line: String, voice: String, assistant: Bool, rate: Double) {
        let words = AVSpeechUtterance(string: line)
        let available = AVSpeechSynthesisVoice.speechVoices()
        let locale = assistant ? "en-GB" : "en-US"
        words.voice = available.first { $0.identifier == voice }
            ?? available.first { $0.language == locale }
        words.rate = Float(rate)
        words.pitchMultiplier = assistant ? 1.15 : 0.95
        words.preUtteranceDelay = 0.22
        speaker.speak(words)
    }

    func pause() { speaker.pauseSpeaking(at: .immediate) }
    func resume() { speaker.continueSpeaking() }
    func stop() {
        endRing()
        speaker.stopSpeaking(at: .immediate)
    }
}

struct SimulationView: View {
    private let catalog = Result { try LocalContent.load("Scenarios", as: [Scenario].self) }

    var body: some View {
        CyberPage(illumination: CyberTheme.simulation) {
            Text("Practise recognising pressure and verifying claims in fictional calls and chats.")
            switch catalog {
            case .success(let scenarios):
                ForEach(scenarios) { scenario in
                    NavigationLink {
                        TrainingSession(scenario: scenario)
                    } label: {
                        GlassSurface(accent: CyberTheme.simulation) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(scenario.title).font(CyberType.module)
                                Text(scenario.difficulty + " · " + (scenario.mode == "call" ? "Call" : "Chat"))
                                    .foregroundStyle(CyberTheme.secondary)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            case .failure:
                EmptyStateView(title: "Training could not load", detail: "Reopen EchoSIM or reinstall the app if the issue persists.", symbol: "exclamationmark.triangle")
            }
        }
        .navigationTitle("EchoSIM")
    }
}

private struct TrainingSession: View {
    let scenario: Scenario
    @EnvironmentObject private var data: LocalData
    @EnvironmentObject private var app: AppState
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var audio = TrainingAudio()
    @AppStorage("voiceFeedback") private var voiceFeedback = true
    @AppStorage("callerVoice") private var callerVoice = ""
    @AppStorage("assistantVoice") private var assistantVoice = ""
    @AppStorage("speechRate") private var speechRate = 0.48
    @State private var run: ScenarioRun?
    @State private var active = false
    @State private var ended = false
    @State private var paused = false
    @State private var muted = false
    @State private var started: Date?

    var body: some View {
        CyberPage(illumination: CyberTheme.simulation) {
            SectionHeader(title: scenario.caller)
            if ended {
                SectionHeader(title: run?.completed == true ? "Training review" : "Session ended")
                Text(scenario.advice)
                if let run, run.completed {
                    Text("Protective decisions: \(run.safeChoices). XP is awarded once per scenario.")
                }
                if let error = data.error { Text(error) }
                if let run, active {
                    DisclosureGroup("Review transcript") {
                        ForEach(run.transcript.indices, id: \.self) { index in
                            Text(run.transcript[index]).padding(.vertical, 4)
                        }
                    }
                }
                NavigationLink("Practise this skill in Learn") { LessonDestination(id: scenario.lesson) }
                Button("Replay", action: prepare).buttonStyle(CyberButtonStyle())
            } else if active, let run {
                if scenario.mode == "call", let started {
                    Text(started, style: .timer).monospacedDigit()
                    Image(systemName: "waveform")
                        .foregroundStyle(CyberTheme.simulation)
                        .symbolEffect(.variableColor, isActive: !reduceMotion && !app.reducedMotion && !paused && !muted && voiceFeedback)
                        .accessibilityHidden(true)
                    Button(paused ? "Resume" : "Pause") {
                        paused.toggle()
                        if paused { audio.pause() } else { audio.resume() }
                    }
                    Button(muted ? "Unmute" : "Mute") {
                        muted.toggle()
                        audio.stop()
                        if !muted && !paused && voiceFeedback { speak(run.node.line, assistant: false) }
                    }
                    Button("End call") { stop() }
                } else {
                    Button("End chat") { stop() }
                }
                SectionHeader(title: "Transcript")
                ForEach(run.transcript.indices, id: \.self) { index in
                    GlassSurface { Text(run.transcript[index]) }
                }
                ForEach(run.node.choices.indices, id: \.self) { index in
                    Button(run.node.choices[index].label) { choose(index) }
                        .buttonStyle(CyberButtonStyle(primary: false))
                        .disabled(paused)
                }
            } else if run != nil {
                Label(scenario.mode == "call" ? "Incoming training call" : "Interactive training chat",
                      systemImage: scenario.mode == "call" ? "phone.arrow.down.left" : "bubble.left")
                Button(scenario.mode == "call" ? "Accept call" : "Start chat", action: accept)
                    .buttonStyle(CyberButtonStyle())
                if scenario.mode == "call" {
                    Button("Decline call", action: stop).buttonStyle(CyberButtonStyle(primary: false))
                }
            } else {
                Text("This training could not be loaded.")
                Button("Try again", action: prepare)
            }
        }
        .navigationTitle(scenario.title)
        .onAppear { if run == nil { prepare() } }
        .onDisappear { audio.stop() }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { audio.stop() }
        }
    }

    private func prepare() {
        audio.stop()
        run = try? ScenarioRun(scenario)
        active = false
        ended = false
        paused = false
        muted = false
        started = nil
        if run != nil && scenario.mode == "call" && voiceFeedback { audio.ring() }
    }

    private func accept() {
        app.selectionFeedback()
        audio.endRing()
        active = true
        started = .now
        if let run { speak(run.node.line, assistant: false) }
    }

    private func choose(_ index: Int) {
        guard var updated = run, let decision = updated.choose(index) else { return }
        app.selectionFeedback()
        run = updated
        audio.stop()
        speak(decision.feedback, assistant: true)
        if updated.completed {
            data.record(id: "scenario." + scenario.id, title: scenario.title, xp: 25, score: updated.safeChoices)
            ended = true
        } else {
            speak(updated.node.line, assistant: false)
        }
    }

    private func speak(_ line: String, assistant: Bool) {
        guard scenario.mode == "call", voiceFeedback, !muted else { return }
        audio.speak(line, voice: assistant ? assistantVoice : callerVoice, assistant: assistant, rate: speechRate)
    }

    private func stop() {
        audio.stop()
        ended = true
    }
}
