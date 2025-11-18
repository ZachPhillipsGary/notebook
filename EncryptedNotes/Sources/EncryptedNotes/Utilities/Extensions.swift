import Foundation
import SwiftUI

// MARK: - Date Extensions
extension Date {
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(self)
    }

    var isThisWeek: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }

    func relativeDateString() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

// MARK: - String Extensions
extension String {
    var isBlank: Bool {
        self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func truncated(to length: Int, trailing: String = "...") -> String {
        if self.count > length {
            return String(self.prefix(length)) + trailing
        }
        return self
    }

    var firstLine: String {
        self.components(separatedBy: .newlines).first ?? ""
    }

    func excerpt(length: Int = 100) -> String {
        let cleaned = self
            .replacingOccurrences(of: "#", with: "")
            .replacingOccurrences(of: "*", with: "")
            .replacingOccurrences(of: "_", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return cleaned.truncated(to: length)
    }
}

// MARK: - Color Extensions
extension Color {
    static let noteBackground = Color("NoteBackground", bundle: .main)
        .fallback(.init(uiColor: .systemBackground))

    static let noteSecondaryBackground = Color("NoteSecondaryBackground", bundle: .main)
        .fallback(.init(uiColor: .secondarySystemBackground))

    private func fallback(_ color: Color) -> Color {
        return self
    }

    #if os(iOS)
    init(uiColor: UIColor) {
        self.init(uiColor)
    }
    #endif
}

// MARK: - View Extensions
extension View {
    /// Applies a condition to the view
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    /// Applies iOS or macOS specific modifiers
    @ViewBuilder
    func iOS<Content: View>(_ modifier: (Self) -> Content) -> some View {
        #if os(iOS)
        modifier(self)
        #else
        self
        #endif
    }

    @ViewBuilder
    func macOS<Content: View>(_ modifier: (Self) -> Content) -> some View {
        #if os(macOS)
        modifier(self)
        #else
        self
        #endif
    }

    @ViewBuilder
    func iPad<Content: View>(_ modifier: (Self) -> Content) -> some View {
        #if os(iOS)
        if UIDevice.current.userInterfaceIdiom == .pad {
            modifier(self)
        } else {
            self
        }
        #else
        self
        #endif
    }
}

// MARK: - Core Data Extensions
extension NSManagedObjectContext {
    /// Safely save context with error handling
    func saveIfNeeded() {
        guard hasChanges else { return }

        do {
            try save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }
}

// MARK: - Data Extensions
extension Data {
    var prettyPrintedSize: String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(count))
    }
}
