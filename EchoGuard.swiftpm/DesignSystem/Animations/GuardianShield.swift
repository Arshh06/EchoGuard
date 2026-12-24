import SwiftUI

struct GuardianShield: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @State private var revealed = false

    private var motionEnabled: Bool { !systemReduceMotion && !state.reducedMotion }

    var body: some View {
        ZStack {
            RadarPulse(expanded: revealed || !motionEnabled)
            ShieldOutline()
                .fill(LinearGradient(colors: [CyberTheme.elevated, CyberTheme.background],
                                     startPoint: .topLeading, endPoint: .bottomTrailing))
            ShieldOutline()
                .stroke(CyberTheme.scan.opacity(0.85), lineWidth: 2)
            Image(systemName: "checkmark")
                .font(.system(size: 31, weight: .semibold))
                .foregroundStyle(CyberTheme.scan)
                .offset(y: -3)
        }
        .frame(width: 140, height: 145)
        .scaleEffect(revealed || !motionEnabled ? 1 : 0.86)
        .opacity(revealed || !motionEnabled ? 1 : 0.40)
        .onAppear {
            withAnimation(motionEnabled ? .easeOut(duration: 0.72) : nil) {
                revealed = true
            }
        }
        .accessibilityHidden(true)
    }
}

private struct ShieldOutline: Shape {
    func path(in rect: CGRect) -> Path {
        let width = rect.width
        let height = rect.height
        var path = Path()
        path.move(to: CGPoint(x: width * 0.5, y: height * 0.16))
        path.addQuadCurve(to: CGPoint(x: width * 0.81, y: height * 0.28),
                          control: CGPoint(x: width * 0.65, y: height * 0.27))
        path.addQuadCurve(to: CGPoint(x: width * 0.5, y: height * 0.85),
                          control: CGPoint(x: width * 0.85, y: height * 0.69))
        path.addQuadCurve(to: CGPoint(x: width * 0.19, y: height * 0.28),
                          control: CGPoint(x: width * 0.15, y: height * 0.69))
        path.addQuadCurve(to: CGPoint(x: width * 0.5, y: height * 0.16),
                          control: CGPoint(x: width * 0.35, y: height * 0.27))
        path.closeSubpath()
        return path
    }
}

struct RadarPulse: View {
    let expanded: Bool

    var body: some View {
        Canvas { context, size in
            for fraction in [0.55, 0.76, 0.99] {
                let diameter = min(size.width, size.height) * fraction
                let ring = CGRect(x: (size.width - diameter) / 2,
                                  y: (size.height - diameter) / 2,
                                  width: diameter, height: diameter)
                context.stroke(Path(ellipseIn: ring), with: .color(CyberTheme.scan.opacity(0.23)))
            }
        }
        .scaleEffect(expanded ? 1 : 0.58)
        .opacity(expanded ? 0.77 : 0.12)
        .accessibilityHidden(true)
    }
}
