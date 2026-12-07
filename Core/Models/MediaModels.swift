import Foundation

enum AppLanguage: String, CaseIterable, Identifiable, Codable {
    case english = "en"
    case hindi = "hi"
    case gujarati = "gu"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .english: return "English"
        case .hindi: return "हिन्दी (Hindi)"
        case .gujarati: return "ગુજરાતી (Gujarati)"
        }
    }

    var locale: Locale {
        Locale(identifier: rawValue)
    }

    var isLatin: Bool {
        self == .english
    }
}

enum MediaCategory: String, CaseIterable, Codable, Identifiable {
    case all = "All"
    case movies = "Movies"
    case series = "Series"
    case anime = "Anime"
    case documentaries = "Docs"

    var id: String { rawValue }

    var localizedKey: String.LocalizationValue {
        switch self {
        case .all: return "category.all"
        case .movies: return "category.movies"
        case .series: return "category.series"
        case .anime: return "category.anime"
        case .documentaries: return "category.docs"
        }
    }
}

enum CatalogSortOption: String, CaseIterable, Identifiable {
    case featured = "Featured"
    case title = "Title"
    case rating = "Rating"
    case year = "Year"

    var id: String { rawValue }
}

struct MediaItem: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let overview: String
    let category: MediaCategory
    let releaseYear: Int
    let rating: Double
    let durationSeconds: TimeInterval
    let posterURL: URL?
    let backdropURL: URL?
    let streamURL: URL?

    var formattedDuration: String {
        let totalMinutes = max(1, Int(durationSeconds) / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}

struct WatchProgress: Codable, Hashable {
    let mediaId: String
    var positionSeconds: TimeInterval
    var durationSeconds: TimeInterval
    var updatedAt: Date

    var completionRatio: Double {
        guard durationSeconds > 0 else { return 0 }
        return min(max(positionSeconds / durationSeconds, 0), 1)
    }

    var completionPercent: Int {
        Int((completionRatio * 100).rounded())
    }

    var isCompleted: Bool {
        completionRatio >= 0.92
    }
}
