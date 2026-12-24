import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

struct EchoScanView: View {
    @EnvironmentObject private var appState: AppState
    @StateObject private var model = EchoScanModel()
    @State private var filePickerPresented = false
    @State private var photo: PhotosPickerItem?
    @State private var clearPrompt = false
    @FocusState private var editorFocused: Bool
    @AccessibilityFocusState private var errorFocused: Bool

    var body: some View {
        CyberPage {
            Text("Check a suspicious message")
                .font(CyberType.screen)
                .accessibilityAddTraits(.isHeader)
            Text("Type, paste, or import text. Review the text before checking it for warning signs.")
                .foregroundStyle(CyberTheme.secondary)

            importControls
            if let status = model.status {
                GlassSurface {
                    VStack(alignment: .leading, spacing: 10) {
                        ProgressView(status)
                        Button("Cancel", action: model.cancel)
                            .buttonStyle(CyberButtonStyle(primary: false))
                    }
                }
            }
            if let error = model.errorMessage {
                GlassSurface(accent: CyberTheme.caution) {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .accessibilityFocused($errorFocused)
                }
            }
            editor
            Button("Check for warning signs") {
                editorFocused = false
                model.analyze()
            }
            .buttonStyle(CyberButtonStyle())
            .disabled(!model.canAnalyze)
            if !model.text.isEmpty {
                Button("Clear input", role: .destructive) { clearPrompt = true }
                    .buttonStyle(CyberButtonStyle(primary: false))
            }
            Label("EchoGuard processes input on this device and keeps no scan history.", systemImage: "lock")
                .font(CyberType.secondary)
                .foregroundStyle(CyberTheme.secondary)
        }
        .navigationTitle("EchoScan")
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .fileImporter(isPresented: $filePickerPresented, allowedContentTypes: [.image, .pdf, .plainText]) { result in
            model.receiveFile(result)
        }
        .onChange(of: photo) { _, selection in
            guard let selection else { return }
            model.receivePhoto(selection)
            photo = nil
        }
        .onChange(of: model.errorMessage) { _, message in
            if message != nil { errorFocused = true }
        }
        .onChange(of: model.showsReport) { _, showing in
            if showing { appState.selectionFeedback() }
        }
        .navigationDestination(isPresented: $model.showsReport) {
            if let report = model.report {
                EchoScanResultView(report: report, clearScan: model.clear)
            }
        }
        .onDisappear(perform: model.cancel)
        .confirmationDialog("Clear this scan input?", isPresented: $clearPrompt) {
            Button("Clear input", role: .destructive, action: model.clear)
        }
    }

    private var importControls: some View {
        VStack(alignment: .leading, spacing: 10) {
            PasteButton(payloadType: String.self) { items in
                if let first = items.first { model.paste(first) }
            }
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .accessibilityHint("Replaces the text in the editor.")

            PhotosPicker(selection: $photo, matching: .images, preferredItemEncoding: .current) {
                Label("Import photo or screenshot", systemImage: "photo")
            }
            .buttonStyle(CyberButtonStyle(primary: false))
            .accessibilityHint("Replaces the editor text after successful extraction.")

            Button {
                editorFocused = false
                filePickerPresented = true
            } label: {
                Label("Import file", systemImage: "doc")
            }
            .buttonStyle(CyberButtonStyle(primary: false))
            .accessibilityHint("Select an image, PDF, or plain-text file.")
        }
        .disabled(model.status != nil)
    }

    private var editor: some View {
        GlassSurface {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Text to check")
                if let notice = model.reviewNotice {
                    Text(notice)
                        .font(CyberType.secondary)
                        .foregroundStyle(CyberTheme.secondary)
                }
                TextEditor(text: $model.text)
                    .focused($editorFocused)
                    .frame(minHeight: 155)
                    .scrollContentBackground(.hidden)
                    .background(CyberTheme.background, in: RoundedRectangle(cornerRadius: 12))
                    .font(CyberType.body)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .accessibilityLabel("Text to check")
                    .accessibilityHint("Review or correct the text before checking it.")
                    .disabled(model.status != nil)
                    .privacySensitive()
                if model.text.utf16.count > ScamDetectionEngine.maximumInputLength {
                    Text("This text is too long to check in one scan. Try a shorter excerpt.")
                        .font(CyberType.secondary)
                        .foregroundStyle(CyberTheme.caution)
                }
            }
        }
    }
}
