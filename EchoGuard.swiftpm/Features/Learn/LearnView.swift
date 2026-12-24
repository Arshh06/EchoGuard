import SwiftUI

struct LearnView: View {
    var body: some View {
        CyberPage {
            SectionHeader(title: "Digital safety topics")
            ForEach(LearningTopic.allCases, id: \.self) { topic in
                NavigationLink {
                    CyberPage {
                        GlassSurface {
                            VStack(alignment: .leading, spacing: 10) {
                                SectionHeader(title: topic.rawValue)
                                Text(topic.introduction)
                                    .foregroundStyle(CyberTheme.secondary)
                            }
                        }
                    }
                    .navigationTitle(topic.rawValue)
                    .navigationBarTitleDisplayMode(.inline)
                } label: {
                    GlassSurface {
                        HStack {
                            Text(topic.rawValue)
                                .font(CyberType.button)
                            Spacer()
                            Image(systemName: "chevron.forward")
                                .foregroundStyle(CyberTheme.scan)
                                .accessibilityHidden(true)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .navigationTitle("Learn")
    }
}

private enum LearningTopic: String, CaseIterable {
    case phishing = "Phishing"
    case influence = "Social engineering"
    case credentials = "Passwords and verification codes"
    case fraud = "Financial fraud"
    case qr = "QR code safety"
    case domains = "URLs and domains"
    case shopping = "Online shopping"
    case jobs = "Fake job offers"
    case accounts = "Account security"
    case identity = "Identity protection"
    case reports = "Reporting cybercrime"

    var introduction: String {
        switch self {
        case .phishing: "Phishing uses deceptive communications to solicit private information or prompt an action."
        case .influence: "Social engineering uses trust, authority or urgency to influence a decision."
        case .credentials: "Passwords and one-time verification codes can grant access to your account. Keep them private."
        case .fraud: "Unexpected payment demands and pressure to transfer money are reasons to pause and verify."
        case .qr: "A QR code can encode a web address or other text. Review the decoded content before acting."
        case .domains: "The hostname is the part of a web address that identifies the destination. A familiar name can appear elsewhere in the address."
        case .shopping: "Check the seller and the total cost before paying. Be wary of requests to move the transaction away from the marketplace."
        case .jobs: "An unexpected offer that demands an upfront fee or promises unusually high pay deserves independent verification."
        case .accounts: "Strong, unique passwords and additional sign-in verification help protect accounts."
        case .identity: "Limit the personal information you share and verify who is asking for it."
        case .reports: "Keep relevant records and verify the official reporting channel for your location."
        }
    }
}
