import CoreTransferable
import CoreGraphics
import Foundation
import ImageIO
import PDFKit
import UniformTypeIdentifiers
import Vision

struct ExtractedScanText: Sendable {
    let text: String
    var pagesWithoutText = 0
}

struct ScanPhoto: Transferable, Sendable {
    let data: Data

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(importedContentType: .image) { file in
            ScanPhoto(data: try ScanFileReader.read(file.file))
        }
    }
}

private enum ScanFileReader {
    private static let limit = 20 * 1024 * 1024

    static func read(_ url: URL) throws -> Data {
        do {
            let values = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
            guard values.isRegularFile == true else { throw ScanInputError.unsupported }
            if let bytes = values.fileSize, bytes > limit { throw ScanInputError.fileTooLarge }
            let handle = try FileHandle(forReadingFrom: url)
            defer { try? handle.close() }

            var data = Data()
            while data.count <= limit {
                try Task.checkCancellation()
                let count = min(64 * 1024, limit + 1 - data.count)
                guard let chunk = try handle.read(upToCount: count), !chunk.isEmpty else { return data }
                data.append(chunk)
            }
            throw ScanInputError.fileTooLarge
        } catch let error as CocoaError where error.code == .fileReadNoPermission {
            throw ScanInputError.accessDenied
        }
    }
}

actor ScanWorker {
    func analyze(_ text: String) throws -> ScamReport {
        try ScamDetectionEngine().analyze(text)
    }

    func extractFile(_ url: URL) throws -> ExtractedScanText {
        let hasScope = url.startAccessingSecurityScopedResource()
        defer { if hasScope { url.stopAccessingSecurityScopedResource() } }
        let type = try url.resourceValues(forKeys: [.contentTypeKey]).contentType
            ?? UTType(filenameExtension: url.pathExtension)
        guard let type else { throw ScanInputError.unsupported }
        let data = try ScanFileReader.read(url)
        switch type {
        case let type where type.conforms(to: .pdf): return try extractPDF(data)
        case let type where type.conforms(to: .image): return try extractImage(data)
        case let type where type.conforms(to: .plainText):
            return try ExtractedScanText(text: checkedText(decodePlainText(data)))
        default: throw ScanInputError.unsupported
        }
    }

    func extractImage(_ data: Data) throws -> ExtractedScanText {
        try Task.checkCancellation()
        let options = [kCGImageSourceShouldCache: false] as CFDictionary
        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: 2800,
            kCGImageSourceShouldCacheImmediately: true
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, options),
              CGImageSourceGetCount(source) == 1,
              let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions as CFDictionary) else {
            throw ScanInputError.unsupported
        }
        return try ExtractedScanText(text: checkedText(recognize(image)))
    }

    private func extractPDF(_ data: Data) throws -> ExtractedScanText {
        try Task.checkCancellation()
        guard let document = PDFDocument(data: data) else { throw ScanInputError.unreadable }
        guard !document.isLocked else { throw ScanInputError.protectedPDF }
        guard document.pageCount > 0 else { throw ScanInputError.unreadable }
        guard document.pageCount <= 12 else { throw ScanInputError.tooManyPages }

        var pages: [String] = []
        var length = 0
        var pagesWithoutText = 0
        for index in 0..<document.pageCount {
            try Task.checkCancellation()
            let text = try autoreleasepool {
                guard let page = document.page(at: index) else { throw ScanInputError.incompletePDF }
                let selectable = page.string?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                if !selectable.isEmpty { return selectable }
                let thumbnail = page.thumbnail(of: CGSize(width: 1600, height: 2000), for: .mediaBox)
                guard let image = thumbnail.cgImage else { throw ScanInputError.incompletePDF }
                return try recognize(image)
            }
            if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                pagesWithoutText += 1
                continue
            }
            length += text.utf16.count + (pages.isEmpty ? 0 : 2)
            guard length <= ScamDetectionEngine.maximumInputLength else { throw ScanInputError.textTooLong }
            pages.append(text)
        }

        return try ExtractedScanText(text: checkedText(pages.joined(separator: "\n\n")),
                                     pagesWithoutText: pagesWithoutText)
    }

    private func recognize(_ image: CGImage) throws -> String {
        try Task.checkCancellation()
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.automaticallyDetectsLanguage = true
        // Avoid correcting spellings in URLs, names and codes.
        request.usesLanguageCorrection = false
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        try handler.perform([request])
        try Task.checkCancellation()
        return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
    }

    private func decodePlainText(_ data: Data) throws -> String {
        let encoding: String.Encoding = data.starts(with: [0xFF, 0xFE]) || data.starts(with: [0xFE, 0xFF])
            ? .utf16 : .utf8
        guard let text = String(data: data, encoding: encoding),
              !text.unicodeScalars.contains(where: {
                  $0.properties.generalCategory == .control && !CharacterSet.whitespacesAndNewlines.contains($0)
              }) else { throw ScanInputError.unsupported }
        return text
    }

    private func checkedText(_ text: String) throws -> String {
        try Task.checkCancellation()
        guard text.utf16.count <= ScamDetectionEngine.maximumInputLength else { throw ScanInputError.textTooLong }
        guard !ScamDetectionEngine.normalize(text).isEmpty else { throw ScanInputError.noText }
        return text
    }
}
