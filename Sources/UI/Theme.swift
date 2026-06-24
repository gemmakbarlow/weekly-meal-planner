import SwiftUI

/// Calming light-blue theme: white background, black text, soft blue accents.
enum Theme {
    static let accent = Color(red: 0.36, green: 0.62, blue: 0.84)        // calm blue
    static let cardBackground = Color(red: 0.93, green: 0.96, blue: 0.99) // very light blue
    static let dropHighlight = Color(red: 0.80, green: 0.90, blue: 0.98)
    static let quickActionAccent = Color(red: 0.52, green: 0.42, blue: 0.80)        // purple
    static let quickActionBackground = Color(red: 0.95, green: 0.93, blue: 0.99)     // very light purple
    static let background = Color.white
    static let primaryText = Color.black
    static let secondaryText = Color(white: 0.35)
    static let cardCornerRadius: CGFloat = 14
}
