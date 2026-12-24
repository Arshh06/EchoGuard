import SwiftUI

struct CyberBackground: View {
    var illumination = CyberTheme.scan

    var body: some View {
        CyberTheme.background
            .overlay {
                RadialGradient(colors: [illumination.opacity(0.13), .clear],
                               center: .topTrailing, startRadius: 0, endRadius: 425)
            }
            .overlay {
                Canvas { context, size in
                    let cell: CGFloat = 28
                    var grid = Path()
                    for x in stride(from: cell / 2, to: size.width, by: cell) {
                        grid.move(to: CGPoint(x: x, y: 0))
                        grid.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    for y in stride(from: cell / 2, to: size.height, by: cell) {
                        grid.move(to: CGPoint(x: 0, y: y))
                        grid.addLine(to: CGPoint(x: size.width, y: y))
                    }
                    context.stroke(grid, with: .color(CyberTheme.scan.opacity(0.085)), lineWidth: 0.5)
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

struct CyberPage<Content: View>: View {
    var illumination = CyberTheme.scan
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
        .background { CyberBackground(illumination: illumination) }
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
    @Environment(\.isEnabled) private var isEnabled
    let primary: Bool

    init(primary: Bool = true) {
        self.primary = primary
    }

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
            .opacity(isEnabled ? (configuration.isPressed ? 0.76 : 1) : 0.48)
    }
}
