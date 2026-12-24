import Foundation

enum IncidentGuide: String, Codable, CaseIterable, Identifiable {
    case finance = "Financial fraud"
    case account = "Account compromise"
    case identity = "Identity theft"
    case code = "Verification code disclosure"
    case phishing = "Phishing"
    case remote = "Remote-access scam"
    case device = "Lost or stolen device"
    case harassment = "Online harassment or extortion"

    var id: Self { self }

    var steps: [String] {
        switch self {
        case .finance: ["Contact your bank or payment provider through its official app or trusted number.", "Ask it to secure the account and flag or dispute the transaction.", "Save transaction references and report promptly through an official channel."]
        case .account: ["Use a trusted device to change the affected password through the official service.", "Sign out unfamiliar sessions and check recovery email addresses or phone numbers.", "Enable an additional sign-in factor and contact the provider if locked out."]
        case .identity: ["Contact the affected institution using contact details you verify independently.", "Secure affected accounts and review recent transactions or identity changes.", "Preserve copies of unfamiliar notices and make a report if identity misuse occurred."]
        case .code: ["Contact the service that issued the code using its official app or site.", "Check for unauthorised sign-ins or transactions and end unfamiliar sessions.", "If the code involved a payment, contact your bank or payment provider immediately."]
        case .phishing: ["Stop interacting with the message and avoid its links and attachments.", "If you entered a password, secure the account from a trusted device.", "Preserve the message and report it to the affected service or relevant authority."]
        case .remote: ["Disconnect the affected device from the network.", "Contact trusted technical support using a different device.", "Secure your accounts from a trusted device and alert your bank if payments may be affected."]
        case .device: ["Use the device maker’s official lost-device service to mark or lock the device.", "Ask your mobile carrier to suspend or replace the SIM.", "Review active account sessions. In India, see Sanchar Saathi for handset blocking."]
        case .harassment: ["If you are in immediate danger, contact local emergency services.", "Stop engaging when safe. Tell a trusted person and use the service’s reporting and blocking tools.", "Preserve message references and dates. Avoid redistributing intimate material."]
        }
    }
}

struct IncidentNote: Codable, Identifiable {
    var id = UUID()
    var title = ""
    var date = Date.now
    var category = IncidentGuide.phishing
    var description = ""
    var actions = ""
    var followUp = ""
}

struct IncidentArchive: Codable {
    var notes: [IncidentNote] = []
    var checked: [String: [Int]] = [:]
}
