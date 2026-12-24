import AVFoundation
import Combine
import PhotosUI
import SwiftUI

@MainActor
final class QRScanState: ObservableObject {
    let driver = QRCameraDriver()
    @Published var payload: String?
    @Published var bounds: CGRect?
    @Published var cameraMessage = "Starting camera…"
    @Published var hasTorch = false
    @Published var torchOn = false
    private var active = false

    init() {
        driver.onScan = { [weak self] text, bounds in
            Task { @MainActor in
                guard let self, self.active, self.payload == nil else { return }
                self.bounds = bounds
                self.payload = text
            }
        }
        driver.onStatus = { [weak self] running, torch in
            Task { @MainActor in
                guard let self, self.active else { return }
                self.hasTorch = torch
                self.cameraMessage = running ? "Point the camera at a QR code." : "Camera unavailable. Use a photo or enter the address."
            }
        }
    }

    func start() async {
        active = true
        let authorised = AVCaptureDevice.authorizationStatus(for: .video) == .authorized
        let allowed: Bool
        if authorised {
            allowed = true
        } else if AVCaptureDevice.authorizationStatus(for: .video) == .notDetermined {
            allowed = await AVCaptureDevice.requestAccess(for: .video)
        } else {
            allowed = false
        }
        guard active, !Task.isCancelled else { return }
        if allowed {
            driver.start()
        } else {
            cameraMessage = "Camera access is unavailable. Allow camera access in Settings or use a photo."
        }
    }

    func stop() {
        active = false
        torchOn = false
        driver.stop()
    }

    func toggleTorch() {
        torchOn.toggle()
        driver.torch(torchOn)
    }
}

struct EchoARView: View {
    @State private var input = ""
    @State private var result: ScanLink?
    @State private var photo: PhotosPickerItem?
    @State private var photoCodes: [String] = []
    @State private var message: String?
    @State private var camera = false
    @State private var clearPrompt = false
    private let reader = QRPhotoReader()

    var body: some View {
        CyberPage(illumination: CyberTheme.qr) {
            Text("Inspect a QR code or web address before deciding whether to trust it.")
            Button("Scan with camera") { camera = true }.buttonStyle(CyberButtonStyle())
            PhotosPicker(selection: $photo, matching: .images) {
                Label("Import QR image", systemImage: "photo")
            }
            .buttonStyle(CyberButtonStyle(primary: false))
            PasteButton(payloadType: String.self) { values in if let value = values.first { input = value; result = nil } }
            TextField("Web address or QR text", text: $input, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .privacySensitive()
                .onChange(of: input) { _, _ in result = nil }
            Button("Inspect destination") { result = QRInspection.assess(input) }
                .buttonStyle(CyberButtonStyle())
                .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if let message { Text(message) }
            if photoCodes.count > 1 {
                SectionHeader(title: "Choose a detected code")
                ForEach(photoCodes, id: \.self) { code in
                    Button(String(code.prefix(100))) { result = QRInspection.assess(code) }.privacySensitive()
                }
            }
            if let result { QRResult(link: result) }
            if result != nil || !input.isEmpty || !photoCodes.isEmpty {
                Button("Clear inspection", role: .destructive) { clearPrompt = true }
            }
        }
        .navigationTitle("EchoAR")
        .task(id: photo) {
            guard let photo else { return }
            message = "Checking photo…"
            photoCodes = []
            result = nil
            do {
                guard let data = try await photo.loadTransferable(type: ScanPhoto.self) else { throw ScanInputError.photoUnavailable }
                let codes = try await reader.read(data.data)
                try Task.checkCancellation()
                photoCodes = codes
                message = codes.isEmpty ? "No QR code was found." : nil
                if codes.count == 1, let code = codes.first { result = QRInspection.assess(code) }
            } catch {
                if !Task.isCancelled { message = "The image could not be read. Try another photo or enter the destination." }
            }
        }
        .sheet(isPresented: $camera) {
            NavigationStack {
                QRCameraView { result = QRInspection.assess($0); camera = false }
            }
        }
        .confirmationDialog("Clear this inspection?", isPresented: $clearPrompt) {
            Button("Clear inspection", role: .destructive) {
                photo = nil
                photoCodes = []
                message = nil
                input = ""
                result = nil
            }
        }
    }
}

private struct QRCameraView: View {
    let finished: (String) -> Void
    @StateObject private var capture = QRScanState()
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @EnvironmentObject private var app: AppState

    var body: some View {
        CyberPage(illumination: CyberTheme.qr) {
            QRPreview(driver: capture.driver, detectedRegion: capture.bounds)
                .frame(height: 310)
                .clipped()
                .overlay {
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(CyberTheme.qr.opacity(capture.payload == nil ? 0.68 : 1), lineWidth: capture.payload == nil ? 2 : 5)
                        .padding(32)
                        .animation(reduceMotion || app.reducedMotion ? nil : .easeOut(duration: 0.2), value: capture.payload != nil)
                }
                .accessibilityHidden(true)
            Text(capture.cameraMessage)
            if let payload = capture.payload {
                SectionHeader(title: "QR code detected")
                QRResult(link: QRInspection.assess(payload), includeGuide: false)
                Button("Keep result") { finished(payload) }.buttonStyle(CyberButtonStyle())
            } else if capture.hasTorch {
                Button(capture.torchOn ? "Turn flashlight off" : "Turn flashlight on", action: capture.toggleTorch)
                    .buttonStyle(CyberButtonStyle(primary: false))
            }
        }
        .navigationTitle("QR camera")
        .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } } }
        .task(id: phase) {
            if phase == .active, capture.payload == nil { await capture.start() } else { capture.stop() }
        }
        .onChange(of: capture.payload) { _, payload in
            if payload != nil { capture.stop(); app.selectionFeedback() }
        }
        .onDisappear(perform: capture.stop)
    }
}

private struct QRResult: View {
    let link: ScanLink
    var includeGuide = true

    var body: some View {
        GlassSurface(accent: link.findings.isEmpty ? CyberTheme.qr : CyberTheme.caution) {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: link.findings.isEmpty ? "Low observed risk" : "Review before acting")
                Text(link.text).font(CyberType.technical).privacySensitive()
                if let host = link.host { Text("Destination host: \(host)").privacySensitive() }
                ForEach(link.findings, id: \.self) { Label($0, systemImage: "exclamationmark.triangle") }
                Text("This is an offline structure check. Verify the destination independently and avoid entering credentials or approving unexpected payments.")
                if includeGuide {
                    NavigationLink("EchoAid phishing checklist") { IncidentGuideView(guide: .phishing) }
                }
            }
        }
    }
}
