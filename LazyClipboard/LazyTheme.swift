import SwiftUI

struct LazyTheme {
    let dark: Bool

    var paper: Color { dark ? Color(rgb: 0x222722) : Color(rgb: 0xfbfaf5) }
    var ink: Color { dark ? Color(rgb: 0xf4f4e9) : Color(rgb: 0x263d33) }
    var muted: Color { dark ? Color(rgb: 0xb8c4b5) : Color(rgb: 0x58675c) }
    var accent: Color { dark ? Color(rgb: 0xe8c46b) : Color(rgb: 0x59784f) }
    var line: Color { dark ? Color(rgb: 0x56604e) : Color(rgb: 0xcdd5ca) }
    var action: Color { dark ? accent : ink }
    var onAction: Color { dark ? Color(rgb: 0x24291f) : paper }

    static let bold = Font.custom("AtkinsonHyperlegibleNext-Bold", size: 32, relativeTo: .largeTitle)
    static let heading = Font.custom("AtkinsonHyperlegibleNext-Bold", size: 24, relativeTo: .title2)
    static let semibold = Font.custom("AtkinsonHyperlegibleNext-SemiBold", size: 18, relativeTo: .headline)
    static let body = Font.custom("AtkinsonHyperlegibleNext-Regular", size: 17, relativeTo: .body)
    static let caption = Font.custom("AtkinsonHyperlegibleNext-Regular", size: 15, relativeTo: .subheadline)
}

private extension Color {
    init(rgb: Int) {
        self.init(
            red: Double((rgb >> 16) & 255) / 255,
            green: Double((rgb >> 8) & 255) / 255,
            blue: Double(rgb & 255) / 255
        )
    }
}
