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

    var summary: String {
        switch self {
        case .scan: "Look for observable warning signs in suspicious messages, screenshots and documents."
        case .simulation: "Practise how to respond to impersonation and pressure in fictional conversations."
        case .aid: "Find the next steps to consider after suspected digital fraud."
        case .qr: "Inspect the content and destination of a QR code before deciding whether to open it."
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

struct ModuleIntroduction: View {
    let module: GuardModule

    var body: some View {
        CyberPage(illumination: module.accent) {
            GlassSurface(accent: module.accent) {
                VStack(alignment: .leading, spacing: 14) {
                    Image(systemName: module.symbol)
                        .font(.largeTitle)
                        .foregroundStyle(module.accent)
                        .accessibilityHidden(true)
                    SectionHeader(title: module.subtitle)
                    Text(module.summary)
                        .foregroundStyle(CyberTheme.secondary)
                }
            }
        }
        .navigationTitle(module.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
}
