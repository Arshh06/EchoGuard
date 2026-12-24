import SwiftUI

struct CyberBackground: View {
    var body: some View {
        CyberTheme.background
            .overlay {
                RadialGradient(colors: [CyberTheme.scan.opacity(0.11), .clear],
                               center: .topTrailing, startRadius: 0, endRadius: 425)
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

struct CyberPage<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                content
            }
            .frame(maxWidth: 780, alignment: .leading)
            .padding(20)
            .frame(maxWidth: .infinity)
        }
        .background { CyberBackground() }
        .foregroundStyle(CyberTheme.primary)
    }
}

struct GlassSurface<Content: View>: View {
    var accent: Color = CyberTheme.border
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: CyberTheme.radius)
                    .fill(LinearGradient(colors: [accent.opacity(0.13), CyberTheme.surface],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            }
            .overlay {
                RoundedRectangle(cornerRadius: CyberTheme.radius)
                    .strokeBorder(accent.opacity(0.4))
                    .allowsHitTesting(false)
            }
    }
}

struct SectionHeader: View {
    let title: String

    var body: some View {
        Text(title)
            .font(CyberType.section)
            .accessibilityAddTraits(.isHeader)
    }
}

struct EmptyStateView: View {
    let title: String
    let detail: String
    let symbol: String

    var body: some View {
        GlassSurface {
            VStack(alignment: .leading, spacing: 9) {
                Label(title, systemImage: symbol)
                    .font(CyberType.section)
                    .accessibilityAddTraits(.isHeader)
                Text(detail)
                    .font(CyberType.body)
                    .foregroundStyle(CyberTheme.secondary)
            }
        }
    }
}

struct CyberButtonStyle: ButtonStyle {
    var primary = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(CyberType.button)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
            .foregroundStyle(primary ? CyberTheme.background : CyberTheme.primary)
            .background(primary ? CyberTheme.scan : CyberTheme.elevated,
                        in: RoundedRectangle(cornerRadius: 14))
            .opacity(configuration.isPressed ? 0.76 : 1)
    }
}
