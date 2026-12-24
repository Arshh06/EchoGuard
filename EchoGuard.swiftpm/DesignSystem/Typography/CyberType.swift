import SwiftUI

enum CyberType {
    static let brand = Font.system(.largeTitle, design: .rounded, weight: .bold)
    static let hero = Font.largeTitle.bold()
    static let screen = Font.title.weight(.semibold)
    static let module = Font.title2.weight(.semibold)
    static let section = Font.title3.weight(.semibold)
    static let button = Font.headline
    static let body = Font.body
    static let secondary = Font.subheadline
    static let technical = Font.system(.footnote, design: .monospaced, weight: .medium)
    static let caption = Font.caption.weight(.medium)
}
