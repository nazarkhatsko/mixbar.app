import Foundation

/// Names of interface languages.
public enum Languages {
    /// A language's name in that language, capitalized: "Українська", "English".
    public static func nativeName(_ code: String) -> String {
        let locale = Locale(identifier: code)
        let name = locale.localizedString(forIdentifier: code) ?? code
        return name.prefix(1).uppercased(with: locale) + name.dropFirst()
    }
}
