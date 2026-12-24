# Cyber Guardian design system

The midnight navy backdrop uses #080F1D. Surfaces use #101C2E and #17263B with #26354A borders. Text uses #F1F5F9 and #94A3B8. Feature accents are cyan #00D9FF, violet #A78BFA, coral #FF6B6B and mint #38E8AD. Caution uses #FFBE55.

Semantic SwiftUI type styles follow Dynamic Type. The brand uses rounded bold system type. Headings use the default system design and technical content uses the monospaced design.

CyberBackground draws a stationary 28-point square grid in one Canvas stroke. Its half-point lines use electric cyan at 8.5% opacity over the midnight navy base. A soft radial glow uses the current module accent while the grid keeps the same cyan. The shared background extends under safe areas, sits behind scrollable content and ignores touches and accessibility focus. It requires no image assets, timers or motion settings.

Original shield and radar artwork use SwiftUI paths and Canvas. The shield reveal and radar pulse are finite and respect system Reduce Motion and the in-app preference. Module cards use symbols and text alongside color. Use native navigation, accessible labels and controls with at least 44-point touch targets.
