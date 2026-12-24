import SwiftUI

enum GuardModule: String, CaseIterable, Identifiable {
    case scan = "EchoScan"
    case simulation = "EchoSIM"
    case aid = "EchoAid"
    case qr = "EchoAR"

    var id: Self { self }

    var subtitle: String {
        switch self {
        case .scan: "Suspicious communications"
        case .simulation: "Interactive scam training"
        case .aid: "Digital incident response"
        case .qr: "QR and destination inspection"
        }
    }

    var symbol: String {
        switch self {
        case .scan: "doc.text.viewfinder"
        case .simulation: "phone"
        case .aid: "cross.case"
        case .qr: "qrcode.viewfinder"
        }
    }

    var accent: Color {
        switch self {
        case .scan: CyberTheme.scan
        case .simulation: CyberTheme.simulation
        case .aid: CyberTheme.aid
        case .qr: CyberTheme.qr
        }
    }
}
