import SwiftUI

struct EchoScanResultView: View {
    let report: ScamReport
    let clearScan: () -> Void
    @State private var clearPrompt = false

    var body: some View {
        CyberPage {
            GlassSurface(accent: riskAccent) {
                VStack(alignment: .leading, spacing: 10) {
                    Label(report.risk.rawValue, systemImage: riskSymbol)
                        .font(CyberType.screen)
                        .foregroundStyle(riskAccent)
                        .accessibilityAddTraits(.isHeader)
                    Text(riskSummary)
                    Text("This offline assessment uses message patterns and link structure. It cannot verify senders, destinations or live reputation.")
                        .font(CyberType.secondary)
                        .foregroundStyle(CyberTheme.secondary)
                }
            }

            if !report.indicators.isEmpty {
                SectionHeader(title: "Warning signs")
                ForEach(report.indicators) { indicator in
                    GlassSurface(accent: CyberTheme.caution) {
                        VStack(alignment: .leading, spacing: 8) {
                            SectionHeader(title: indicator.title)
                            Text(indicator.explanation)
                            ForEach(indicator.evidence, id: \.self) { evidence in
                                if let range = Range(evidence, in: report.text) {
                                    Text("Matched text: \(String(report.text[range]))")
                                        .foregroundStyle(CyberTheme.caution)
                                        .privacySensitive()
                                }
                            }
                        }
                    }
                }
            }

            if !report.text.isEmpty {
                GlassSurface {
                    DisclosureGroup("Review checked text") {
                        Text(highlightedText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 8)
                            .privacySensitive()
                    }
                }
            }

            if !report.links.isEmpty {
                SectionHeader(title: "Extracted web addresses")
                ForEach(report.links) { link in LinkFindingView(link: link) }
                if report.additionalLinksOmitted {
                    Text("Only the first 30 distinct web addresses were assessed. Check a shorter excerpt to inspect the remaining addresses.")
                        .font(CyberType.secondary)
                }
            }

            SectionHeader(title: "What you can do")
            ForEach(report.actions, id: \.self) { action in
                Text(action.rawValue)
            }
            NavigationLink {
                EchoScanGuidance(actions: report.actions)
            } label: {
                Label("See EchoAid guidance", systemImage: "cross.case")
            }
            .buttonStyle(CyberButtonStyle())

            Button("Clear scan and return", role: .destructive) { clearPrompt = true }
                .buttonStyle(CyberButtonStyle(primary: false))
        }
        .navigationTitle("Scan results")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Clear this scan and its results?", isPresented: $clearPrompt) {
            Button("Clear scan", role: .destructive, action: clearScan)
        }
    }

    private var riskAccent: Color {
        switch report.risk {
        case .insufficient: CyberTheme.secondary
        case .low: CyberTheme.scan
        case .caution: CyberTheme.caution
        case .high: CyberTheme.aid
        }
    }

    private var riskSymbol: String {
        switch report.risk {
        case .insufficient: "questionmark.circle"
        case .low: "magnifyingglass"
        case .caution: "exclamationmark.triangle"
        case .high: "exclamationmark.octagon"
        }
    }

    private var riskSummary: String {
        switch report.risk {
        case .insufficient: "There is too little information to assess. Return to the editor and add more context."
        case .low: "No significant warning indicators were detected. Verify the sender before acting."
        case .caution: "The text contains signs worth checking before you respond, pay, or share information."
        case .high: "The text contains a combination of significant warning signs. Pause and verify through a trusted channel."
        }
    }

    private var highlightedText: AttributedString {
        var result = AttributedString(report.text)
        for evidence in report.indicators.flatMap(\.evidence) {
            guard let range = Range(evidence, in: report.text),
                  let start = AttributedString.Index(range.lowerBound, within: result),
                  let end = AttributedString.Index(range.upperBound, within: result) else { continue }
            result[start..<end].foregroundColor = CyberTheme.caution
            result[start..<end].underlineStyle = .single
        }
        return result
    }
}

private struct LinkFindingView: View {
    let link: ScanLink

    var body: some View {
        GlassSurface {
            VStack(alignment: .leading, spacing: 8) {
                Text(link.text)
                    .font(CyberType.technical)
                    .privacySensitive()
                if let host = link.host {
                    Text("Destination host: \(host)")
                        .privacySensitive()
                }
                if link.findings.isEmpty {
                    Text("No structural warning found. Verify the destination independently.")
                        .foregroundStyle(CyberTheme.secondary)
                } else {
                    ForEach(link.findings, id: \.self) { finding in
                        Label(finding, systemImage: "exclamationmark.triangle")
                            .foregroundStyle(CyberTheme.caution)
                    }
                }
            }
        }
    }
}

private struct EchoScanGuidance: View {
    let actions: [ProtectiveAction]

    var body: some View {
        CyberPage(illumination: CyberTheme.aid) {
            SectionHeader(title: "Protective steps after a scan")
            ForEach(actions, id: \.self) { action in
                GlassSurface(accent: CyberTheme.aid) {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: action.rawValue)
                        Text(action.advice)
                        NavigationLink("Open response checklist") {
                            IncidentGuideView(guide: guide(for: action))
                        }
                    }
                }
            }
        }
        .navigationTitle("EchoAid")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func guide(for action: ProtectiveAction) -> IncidentGuide {
        switch action {
        case .verify, .link: .phishing
        case .credentials: .account
        case .payment: .finance
        case .remote: .remote
        }
    }
}
