import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var state: AppState
    @EnvironmentObject private var data: LocalData
    @Environment(\.dynamicTypeSize) private var typeSize

    private var columns: [GridItem] {
        typeSize.isAccessibilitySize
            ? [GridItem(.flexible())]
            : [GridItem(.adaptive(minimum: 230), spacing: 12, alignment: .top)]
    }

    var body: some View {
        CyberPage {
            GlassSurface(accent: CyberTheme.scan) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 14) {
                        heroCopy
                        GuardianShield()
                    }
                    VStack(alignment: .leading, spacing: 10) {
                        GuardianShield()
                        heroCopy
                    }
                }
            }

            NavigationLink {
                EchoAidView()
            } label: {
                Label("Incident assistance", systemImage: "cross.case")
            }
            .buttonStyle(CyberButtonStyle(primary: false))

            SectionHeader(title: "Defence toolkit")
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(GuardModule.allCases) { module in
                    NavigationLink {
                        if module == .scan {
                            EchoScanView()
                        } else if module == .simulation {
                            SimulationView()
                        } else if module == .aid {
                            EchoAidView()
                        } else {
                            EchoARView()
                        }
                    } label: {
                        ModuleCard(module: module)
                    }
                    .buttonStyle(.plain)
                }
            }

            Button {
                state.selectionFeedback()
                state.selectedTab = .learn
            } label: {
                Label("Explore learning topics", systemImage: "book")
            }
            .buttonStyle(CyberButtonStyle())
            if let latest = data.records.last {
                LearningSummary()
                Text("Most recent: \(latest.title)").font(CyberType.secondary)
            }
        }
        .navigationTitle("EchoGuard")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var heroCopy: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("EchoGuard")
                .font(CyberType.brand)
                .foregroundStyle(CyberTheme.scan)
                .accessibilityHidden(true)
            Text("Stay Alert. Stay Safer.")
                .font(CyberType.hero)
                .accessibilityAddTraits(.isHeader)
            Text("Your digital defence system.")
                .foregroundStyle(CyberTheme.secondary)
        }
    }
}

struct ModuleCard: View {
    let module: GuardModule

    var body: some View {
        GlassSurface(accent: module.accent) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: module.symbol)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(module.accent)
                    .accessibilityHidden(true)
                Text(module.rawValue)
                    .font(CyberType.module)
                    .foregroundStyle(CyberTheme.primary)
                Text(module.subtitle)
                    .font(CyberType.secondary)
                    .foregroundStyle(CyberTheme.secondary)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
