import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @AccessibilityFocusState private var focusedStep: Step?
    @State private var step = Step.welcome

    private enum Step: Int, CaseIterable {
        case welcome, threats, toolkit, privacy

        var heading: String {
            switch self {
            case .welcome: "Stay Alert. Stay Safer."
            case .threats: "Understand the threat"
            case .toolkit: "Your defence toolkit"
            case .privacy: "Your privacy matters"
            }
        }

        var action: String {
            switch self {
            case .welcome: "Get Started"
            case .privacy: "Enter EchoGuard"
            default: "Next"
            }
        }
    }

    var body: some View {
        ScrollViewReader { scroll in
            page
                .onChange(of: step) { _, destination in
                    scroll.scrollTo("onboarding-top", anchor: .top)
                    focusedStep = destination
                }
        }
    }

    private var page: some View {
        CyberPage {
            Text("EchoGuard")
                .font(CyberType.brand)
                .foregroundStyle(CyberTheme.scan)
                .id("onboarding-top")
            indicators
            Text(step.heading)
                .font(CyberType.hero)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($focusedStep, equals: step)
            pageContent
            Button(step.action, action: advance)
                .buttonStyle(CyberButtonStyle())
            if step != .welcome {
                Button("Back") {
                    if let previous = Step(rawValue: step.rawValue - 1) { move(to: previous) }
                }
                .buttonStyle(CyberButtonStyle(primary: false))
            }
            Button {
                state.selectionFeedback()
                state.finishOnboarding()
            } label: {
                Text("Skip")
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityHint("Go directly to EchoGuard.")
        }
    }

    private var indicators: some View {
        HStack(spacing: 8) {
            ForEach(Step.allCases, id: \.rawValue) { item in
                Capsule()
                    .fill(item == step ? CyberTheme.scan : CyberTheme.secondary.opacity(0.45))
                    .frame(width: item == step ? 28 : 9, height: 6)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(step.rawValue + 1) of \(Step.allCases.count)")
    }

    @ViewBuilder
    private var pageContent: some View {
        switch step {
        case .welcome:
            GuardianShield()
                .frame(maxWidth: .infinity)
            Text("EchoGuard helps you spot suspicious communications and practise safer responses.")
        case .threats:
            GlassSurface(accent: CyberTheme.caution) {
                VStack(alignment: .leading, spacing: 12) {
                    Label("Impersonation", systemImage: "person.crop.circle.badge.exclamationmark")
                    Label("Pressure to act quickly", systemImage: "clock.badge.exclamationmark")
                    Label("Requests for money or private details", systemImage: "exclamationmark.bubble")
                }
                .foregroundStyle(CyberTheme.caution)
            }
            Text("Scammers use social engineering to gain your trust or pressure you. Phishing tries to get you to reveal private information. Other scams may pressure you into sending money.")
        case .toolkit:
            ForEach(GuardModule.allCases) { module in
                ModuleCard(module: module)
            }
        case .privacy:
            Image(systemName: "hand.raised.fill")
                .font(.largeTitle)
                .foregroundStyle(CyberTheme.qr)
                .accessibilityHidden(true)
            Text("EchoGuard is designed to analyse suspicious inputs on your device. It requires no account and stores your app preferences locally.")
        }
    }

    private func advance() {
        if let next = Step(rawValue: step.rawValue + 1) {
            move(to: next)
        } else {
            state.selectionFeedback()
            state.finishOnboarding()
        }
    }

    private func move(to destination: Step) {
        state.selectionFeedback()
        withAnimation(systemReduceMotion || state.reducedMotion ? nil : .easeInOut(duration: 0.23)) {
            step = destination
        }
    }
}
