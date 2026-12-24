import Foundation

enum ScanURLStructure {
    static func inspect(_ original: String, detectedURL: URL) -> ScanLink {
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
