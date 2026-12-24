import Foundation
import NaturalLanguage

enum ObservedRisk: String, Sendable {
    case insufficient = "Insufficient information"
    case low = "Low observed risk"
    case caution = "Caution"
    case high = "High observed risk"
}

enum ProtectiveAction: String, Sendable, CaseIterable {
    case verify = "Verify the sender independently"
    case credentials = "Protect your account and verification codes"
    case payment = "Pause before sending money"
    case remote = "Keep control of your device"
    case link = "Avoid using links supplied in the message"

    var advice: String {
        switch self {
        case .verify: "Contact the organisation or person using a number or app you already trust."
        case .credentials: "If you shared a password, change it from the official app or site on a trusted device. Review recent sign-ins and contact the provider if you are locked out."
        case .payment: "If you sent money or gave out card details, contact your bank or payment provider using its official app or the number on your card."
        case .remote: "If you granted remote access, disconnect the device from the network and contact trusted technical support from another device."
        case .link: "Open the service through its official app or an address you already trust. If you entered information, take the relevant account or payment steps."
        }
    }
}

struct ScamIndicator: Identifiable, Sendable {
    let id: String
    let title: String
    let explanation: String
    let weight: Int
    let action: ProtectiveAction
    let evidence: [NSRange]
}

struct ScanLink: Identifiable, Sendable {
    let text: String
    let host: String?
    let findings: [String]
    var id: String { text }
}

struct ScamReport: Sendable {
    let text: String
    let risk: ObservedRisk
    let indicators: [ScamIndicator]
    let links: [ScanLink]
    let additionalLinksOmitted: Bool

    var actions: [ProtectiveAction] {
        ProtectiveAction.allCases.filter { action in
            action == .verify || indicators.contains { $0.action == action }
        }
    }
}

/// Optional local inference boundary. The heuristic engine remains independent of model output.
/// A future adapter can supply a label and model revision for separate evaluation.
protocol LocalScamClassifier: Sendable {
    func classify(_ text: String) async throws -> LocalScamClassification
}

struct LocalScamClassification: Sendable {
    let label: String
    let modelRevision: String
}

struct ScamDetectionEngine: Sendable {
    static let maximumInputLength = 24_000
    private static let maximumLinks = 30

    private struct Rule: Sendable {
        let id: String
        let title: String
        let explanation: String
        let weight: Int
        let action: ProtectiveAction
        let pattern: String

        init(_ id: String, _ title: String, _ explanation: String, _ weight: Int,
             _ action: ProtectiveAction, _ pattern: String) {
            self.id = id
            self.title = title
            self.explanation = explanation
            self.weight = weight
            self.action = action
            self.pattern = pattern
        }
    }

    private static let rules: [Rule] = [
        Rule("urgency", "Pressure to act quickly", "A tight deadline can discourage independent verification.", 2, .verify,
             #"\b(?:act now|respond immediately|urgent action|final warning|within \d{1,3} (?:minutes?|hours?))\b"#),
        Rule("threat", "Threat or intimidation", "Threats of arrest or legal action can be used to pressure you into responding.", 3, .verify,
             #"\b(?:arrest warrant|you (?:will|could) be arrested|avoid arrest|legal action will be taken|digital arrest)\b"#),
        Rule("credentials", "Request for credentials or codes", "An unsolicited request for a password, PIN, banking login or one-time code could give the sender control of an account.", 5, .credentials,
             #"\b(?:send|share|provide|tell us|reply with|enter|confirm|verify|give(?: me| us)?)\s+(?:(?:me|us|your|the|current|online|banking|account)\s+){0,5}(?:password|passcode|pin|otp|(?:one[- ]time|verification|security) code|(?:bank(?:ing)? )?(?:login|credentials)|card number)\b"#),
        Rule("authority", "Claimed authority", "A sender can claim to represent a bank, support team or public authority. Verify the claim through a channel you already trust.", 2, .verify,
             #"\b(?:calling from your bank|from (?:the|our) fraud department|this is (?:your bank|the police|technical support)|official tax department)\b"#),
        Rule("payment", "Unexpected fee or unusual payment", "Upfront fees and payment via gift cards, cryptocurrency or wire transfers deserve independent verification.", 4, .payment,
             #"\b(?:pay|send|purchase|buy|transfer)\s+(?:(?:the|a|an|your|us|with|via|using|by|in)\s+){0,5}(?:gift cards?|(?:bitcoin|crypto(?:currency)?)|wire transfer|(?:processing|registration|release|upfront|redelivery|customs) fee)\b"#),
        Rule("job", "Suspicious job offer", "Unsolicited offers may promise easy earnings or ask applicants to pay before they can work.", 3, .payment,
             #"\b(?:(?:job offer|hiring|work from home).{0,65}(?:no interview|registration fee|pay upfront|guaranteed daily income)|pay to start work|earn money by completing tasks)\b"#),
        Rule("investment", "Unrealistic investment promise", "A guarantee of outsized returns is a reason to stop and investigate independently.", 3, .payment,
             #"\b(?:guaranteed (?:profits?|returns?|daily income)|double your money|risk[- ]free investment)\b"#),
        Rule("prize", "Unexpected prize", "Prize claims can be used to request fees or personal information.", 2, .verify,
             #"\b(?:claim (?:your|the) (?:prize|winnings)|you (?:have won|won) (?:a|the) (?:lottery|prize)|lottery winner)\b"#),
        Rule("delivery", "Delivery problem claim", "Check delivery issues in the carrier's official app or through a tracking number you already have.", 2, .link,
             #"\b(?:delivery (?:attempt failed|failed|is on hold)|package (?:is on hold|could not be delivered)|parcel (?:is being held|delivery failed)|redelivery fee)\b"#),
        Rule("account", "Account suspension claim", "Account restriction warnings may push you into a fake sign-in or recovery flow.", 2, .credentials,
             #"\b(?:account (?:has been|will be|is) (?:locked|suspended|disabled)|verify your account to avoid suspension)\b"#),
        Rule("remote", "Request for remote access", "Remote-control tools can give someone access to files, accounts and payments on your device.", 5, .remote,
             #"\b(?:(?:install|download|open)\s+(?:anydesk|teamviewer|quick assist)|(?:allow|grant) (?:me |us )?remote access|share your screen)\b"#),
        Rule("secrecy", "Pressure to keep it secret", "Pressure to keep a conversation private can prevent you from getting a second opinion.", 3, .verify,
             #"\b(?:do not tell anyone|don['’]t tell anyone|keep this (?:secret|between us)|do not contact your bank|don['’]t call your bank)\b"#)
    ]

    func analyze(_ input: String) throws -> ScamReport {
        guard input.utf16.count <= Self.maximumInputLength else { throw ScanInputError.textTooLong }
        let text = Self.normalize(input)
        let fullRange = NSRange(text.startIndex..<text.endIndex, in: text)
        var indicators: [ScamIndicator] = []

        for rule in Self.rules {
            try Task.checkCancellation()
            let expression = try NSRegularExpression(pattern: rule.pattern, options: [.caseInsensitive, .dotMatchesLineSeparators])
            let evidence = expression.matches(in: text, range: fullRange).lazy
                .map(\.range)
                .filter { !Self.isNegatedRequest($0, in: text) }
                .prefix(5)
            let ranges = Array(evidence)
            if !ranges.isEmpty {
                indicators.append(ScamIndicator(id: rule.id, title: rule.title, explanation: rule.explanation,
                                                weight: rule.weight, action: rule.action, evidence: ranges))
            }
        }

        let detector = try NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        let candidates = detector.matches(in: text, range: fullRange)
        var links: [ScanLink] = []
        var seen = Set<String>()
        var linkEvidence: [NSRange] = []
        var strongLink = false
        var additionalLinksOmitted = false
        for match in candidates {
            try Task.checkCancellation()
            guard let url = match.url, let scheme = url.scheme?.lowercased(),
                  scheme == "http" || scheme == "https", let range = Range(match.range, in: text) else { continue }
            let original = String(text[range])
            guard seen.insert(original).inserted else { continue }
            if links.count >= Self.maximumLinks {
                additionalLinksOmitted = true
                break
            }
            let link = Self.inspect(original, detectedURL: url)
            links.append(link)
            if !link.findings.isEmpty {
                linkEvidence.append(match.range)
                strongLink = strongLink || URLComponents(url: url, resolvingAgainstBaseURL: false)?.user != nil
            }
        }
        if !linkEvidence.isEmpty {
            indicators.append(ScamIndicator(id: "url", title: "Unusual link structure",
                                            explanation: "One or more extracted links has a structural warning. Review the individual findings before deciding what to do.",
                                            weight: strongLink ? 5 : 2, action: .link, evidence: Array(linkEvidence.prefix(5))))
        }

        try Task.checkCancellation()
        let points = indicators.reduce(0) { $0 + $1.weight }
        let risk: ObservedRisk
        switch points {
        case 7...: risk = .high
        case 2...: risk = .caution
        default: risk = links.isEmpty && !Self.hasEnoughWords(text) ? .insufficient : .low
        }

        return ScamReport(text: text, risk: risk, indicators: indicators, links: links,
                          additionalLinksOmitted: additionalLinksOmitted)
    }

    static func normalize(_ input: String) -> String {
        var scalars = String.UnicodeScalarView()
        for scalar in input.unicodeScalars where scalar.properties.generalCategory != .format {
            scalars.append(scalar)
        }
        return String(scalars)
            .precomposedStringWithCanonicalMapping
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func hasEnoughWords(_ text: String) -> Bool {
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.string = text
        var count = 0
        tokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { range, _ in
            if text[range].contains(where: \.isLetter) { count += 1 }
            return count < 4
        }
        return count >= 4
    }

    private static func isNegatedRequest(_ match: NSRange, in text: String) -> Bool {
        guard let range = Range(match, in: text) else { return false }
        let prefix = String(text[..<range.lowerBound].suffix(36))
        return prefix.range(of: #"\b(?:never|don['’]t|do not|should not|must not|won['’]t)\s+$"#,
                            options: [.regularExpression, .caseInsensitive]) != nil
    }

    private static func inspect(_ original: String, detectedURL: URL) -> ScanLink {
        let components = URLComponents(url: detectedURL, resolvingAgainstBaseURL: false)
        let host = components?.host
        let asciiHost = detectedURL.host(percentEncoded: true)?.lowercased() ?? ""
        var findings: [String] = []
        if original.lowercased().hasPrefix("http://") { findings.append("The address explicitly uses unencrypted HTTP.") }
        if components?.user != nil || components?.password != nil {
            findings.append("The address includes a user-information field before the destination host.")
        }
        if asciiHost.split(separator: ".").contains(where: { $0.hasPrefix("xn--") })
            || host?.unicodeScalars.contains(where: { !$0.isASCII }) == true {
            findings.append("The hostname uses internationalised characters. Compare the spelling with an address you trust.")
        }
        if asciiHost.contains(":")
            || (asciiHost.split(separator: ".").count == 4 && asciiHost.split(separator: ".").allSatisfy { UInt8($0) != nil }) {
            findings.append("The address uses a numeric IP destination.")
        }
        if let port = components?.port,
           port != (components?.scheme?.lowercased() == "https" ? 443 : 80) {
            findings.append("The address specifies an uncommon port.")
        }
        if ["bit.ly", "tinyurl.com", "t.co", "ow.ly", "is.gd", "buff.ly"].contains(asciiHost) {
            findings.append("A known shortening service hides the final destination.")
        }
        let authorityStart = original.range(of: "://")?.upperBound ?? original.startIndex
        let authority = original[authorityStart...].prefix { !"/?#".contains($0) }
        if authority.contains("%") {
            findings.append("The visible authority includes percent-encoded characters.")
        }
        if original.utf16.count > 220 {
            findings.append("The long address can make the destination or parameters hard to inspect.")
        }
        return ScanLink(text: original, host: host, findings: findings)
    }
}
