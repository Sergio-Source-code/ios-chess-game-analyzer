import SwiftUI

enum Theme {
    static let gold = Color(red: 0.95, green: 0.72, blue: 0.29)
    static let amber = Color(red: 0.76, green: 0.42, blue: 0.11)
    static let lightSquare = Color(red: 0.93, green: 0.85, blue: 0.70)
    static let darkSquare = Color(red: 0.55, green: 0.38, blue: 0.26)
    static let card = Color(red: 0.14, green: 0.12, blue: 0.11)
    static let bgTop = Color(red: 0.10, green: 0.09, blue: 0.09)
    static let bgBottom = Color(red: 0.19, green: 0.12, blue: 0.08)
    static let good = Color(red: 0.35, green: 0.78, blue: 0.45)
    static let bad = Color(red: 0.92, green: 0.33, blue: 0.30)
    static let blue = Color(red: 0.30, green: 0.62, blue: 0.95)

    static var background: LinearGradient {
        LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)
    }
    static var goldGradient: LinearGradient {
        LinearGradient(colors: [gold, amber], startPoint: .top, endPoint: .bottom)
    }
}

struct CardStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(Theme.card.opacity(0.9), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Color.white.opacity(0.06)))
    }
}

extension View {
    func card() -> some View { modifier(CardStyle()) }
}
