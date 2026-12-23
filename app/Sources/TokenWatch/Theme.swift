import SwiftUI

enum AppTheme {
    /// A warm orange accent for Claude
    static let claudeAccent: Color = Color(red: 0.95, green: 0.45, blue: 0.10)

    /// A medium blue accent for Codex
    static let codexAccent: Color = Color(red: 0.10, green: 0.50, blue: 0.95)

    /// A green accent for Gemini
    static let geminiAccent: Color = Color(red: 0.20, green: 0.66, blue: 0.33)

    /// A purple accent for Z.ai
    static let zaiAccent: Color = Color(red: 0.56, green: 0.24, blue: 0.86)

    /// A navy blue accent for Muse
    static let museAccent: Color = Color(red: 0.12, green: 0.19, blue: 0.42)

    /// A teal accent for AliCloud
    static let alicloudAccent: Color = Color(red: 0.06, green: 0.55, blue: 0.55)

    /// A rose accent for Command Code
    static let commandCodeAccent: Color = Color(red: 0.80, green: 0.22, blue: 0.48)

    /// Returns the provider's accent for lines and bars, stepped where needed to
    /// keep at least 3:1 contrast with the light or dark window background.
    static func chartAccent(for provider: ProviderKind, dark: Bool) -> Color {
        guard dark else {
            switch provider {
            case .claude: return Color(red: 0.88, green: 0.38, blue: 0.04)
            case .gemini: return Color(red: 0.14, green: 0.57, blue: 0.27)
            default: return accent(for: provider)
            }
        }
        switch provider {
        case .zai: return Color(red: 0.70, green: 0.48, blue: 0.96)
        case .muse: return Color(red: 0.62, green: 0.70, blue: 0.92)
        case .codex: return Color(red: 0.25, green: 0.60, blue: 1.00)
        case .alicloud: return Color(red: 0.12, green: 0.66, blue: 0.66)
        case .commandCode: return Color(red: 0.92, green: 0.38, blue: 0.62)
        default: return accent(for: provider)
        }
    }

    /// Returns the accent color for the given provider.
    /// - Parameter provider: The provider kind to get the accent for
    /// - Returns: The accent color associated with the provider
    static func accent(for provider: ProviderKind) -> Color {
        switch provider {
        case .claude:
            return claudeAccent
        case .codex:
            return codexAccent
        case .gemini:
            return geminiAccent
        case .zai:
            return zaiAccent
        case .muse:
            return museAccent
        case .alicloud:
            return alicloudAccent
        case .commandCode:
            return commandCodeAccent
        }
    }
}
