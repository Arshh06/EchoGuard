import Combine
import Foundation
import PhotosUI
import SwiftUI

@MainActor
final class EchoScanModel: ObservableObject {
    @Published var text = "" {
        didSet {
            guard oldValue != text else { return }
            report = nil
            errorMessage = nil
        }
    }
    @Published private(set) var status: String?
    @Published private(set) var errorMessage: String?
    @Published private(set) var reviewNotice: String?
    @Published private(set) var report: ScamReport?
    @Published var showsReport = false

    private enum Output {
        case imported(ExtractedScanText)
        case analyzed(ScamReport)
    }

    private let worker = ScanWorker()
    private var task: Task<Void, Never>?

    var canAnalyze: Bool {
        status == nil && !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func paste(_ pasted: String) {
        guard status == nil else { return }
        guard pasted.utf16.count <= ScamDetectionEngine.maximumInputLength else {
            showError(ScanInputError.textTooLong)
            return
        }
        text = pasted
        reviewNotice = nil
        errorMessage = nil
    }

    func receiveFile(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            start("Extracting text…") { [worker] in .imported(try await worker.extractFile(url)) }
        case .failure(let error):
            guard (error as? CocoaError)?.code != .userCancelled else { return }
            showError(error)
        }
    }

    func receivePhoto(_ item: PhotosPickerItem) {
        start("Reading photo…", fallback: .photoUnavailable) { [worker] in
            guard let photo = try await item.loadTransferable(type: ScanPhoto.self) else {
                throw ScanInputError.photoUnavailable
            }
            return .imported(try await worker.extractImage(photo.data))
        }
    }

    func analyze() {
        guard canAnalyze else { return }
        guard text.utf16.count <= ScamDetectionEngine.maximumInputLength else {
            showError(ScanInputError.textTooLong)
            return
        }
        start("Checking text…") { [worker, text] in .analyzed(try await worker.analyze(text)) }
    }

    func clear() {
        cancel()
        showsReport = false
        text = ""
        report = nil
        errorMessage = nil
        reviewNotice = nil
    }

    func cancel() {
        task?.cancel()
        task = nil
        status = nil
    }

    private func start(_ label: String, fallback: ScanInputError = .unreadable,
                       operation: @escaping @MainActor () async throws -> Output) {
        cancel()
        errorMessage = nil
        status = label
        task = Task { [weak self] in
            do {
                let output = try await operation()
                try Task.checkCancellation()
                self?.finish(output)
            } catch {
                guard !Task.isCancelled else { return }
                self?.showError(error, fallback: fallback)
                self?.task = nil
                self?.status = nil
            }
        }
    }

    private func finish(_ output: Output) {
        task = nil
        status = nil
        switch output {
        case .imported(let extracted):
            text = extracted.text
            reviewNotice = extracted.pagesWithoutText > 0
                ? "\(extracted.pagesWithoutText) PDF page(s) yielded no text. Check the document and add any missing text."
                : "Review the extracted text and correct any errors before checking it."
        case .analyzed(let analyzed):
            report = analyzed
            showsReport = true
        }
    }

    private func showError(_ error: Error, fallback: ScanInputError = .unreadable) {
        let issue = error as? ScanInputError
            ?? ((error as? CocoaError)?.code == .fileReadNoPermission ? .accessDenied : fallback)
        errorMessage = issue.errorDescription
    }
}
