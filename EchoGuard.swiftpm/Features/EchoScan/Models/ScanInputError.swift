import Foundation

enum ScanInputError: LocalizedError, Equatable {
    case textTooLong
    case fileTooLarge
    case unreadable
    case unsupported
    case protectedPDF
    case tooManyPages
    case noText
    case incompletePDF
    case accessDenied
    case photoUnavailable

    var errorDescription: String? {
        switch self {
        case .textTooLong: "This input is too long. Scan a shorter excerpt."
        case .fileTooLarge: "This file exceeds 20 MB. Select a smaller file or paste an excerpt."
        case .unreadable: "This file could not be read. Try another copy or paste the text."
        case .unsupported: "Choose a readable image, PDF, or plain-text file."
        case .protectedPDF: "This PDF is locked. Import an unlocked copy or paste the text."
        case .tooManyPages: "This PDF exceeds 12 pages. Import a shorter document or paste an excerpt."
        case .noText: "No readable text was found. Try a clearer image or enter the text directly."
        case .incompletePDF: "Text could not be extracted from every page. Import a shorter PDF or paste the relevant text."
        case .accessDenied: "The selected file could not be accessed. Try selecting it again in Files or paste an excerpt."
        case .photoUnavailable: "The selected photo could not be loaded. Choose an image available on this device or use Files."
        }
    }
}
