import Foundation

enum CatalogError: LocalizedError {
    case invalidURL
    case insecureScheme
    case networkFailure(String)
    case decodingFailure

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The catalog feed URL is invalid."
        case .insecureScheme:
            return "Only HTTPS endpoints are permitted for catalog requests."
        case .networkFailure(let detail):
            return "Unable to load catalog: \(detail)"
        case .decodingFailure:
            return "Catalog data format could not be read."
        }
    }
}

final class CatalogService {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    /// Fetches catalog items over HTTPS when a valid feed URL is supplied,
    /// falling back cleanly to curated test items for immediate v1 playback testing.
    func fetchCatalog(feedURLString: String? = nil) async throws -> [MediaItem] {
        let candidateFeed = feedURLString ?? KeychainStore.shared.loadCustomFeedURL()
        if let raw = candidateFeed?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty {
            guard let url = URL(string: raw) else {
                throw CatalogError.invalidURL
            }
            guard url.scheme?.lowercased() == "https" else {
                throw CatalogError.insecureScheme
            }

            var request = URLRequest(url: url)
            request.timeoutInterval = 15
            request.cachePolicy = .reloadRevalidatingCacheData

            if let token = KeychainStore.shared.loadStreamToken(), !token.isEmpty {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }

            do {
                let (data, response) = try await session.data(for: request)
                if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                    throw CatalogError.networkFailure("Server returned status \(http.statusCode).")
                }
                let decoded = try JSONDecoder().decode([MediaItem].self, from: data)
                return decoded.filter { item in
                    guard let stream = item.streamURL else { return true }
                    return stream.scheme?.lowercased() == "https"
                }
            } catch let err as CatalogError {
                throw err
            } catch is DecodingError {
                throw CatalogError.decodingFailure
            } catch {
                throw CatalogError.networkFailure(error.localizedDescription)
            }
        }

        try await Task.sleep(for: .milliseconds(350))
        return Self.sampleCatalog
    }

    static let sampleCatalog: [MediaItem] = [
        MediaItem(
            id: "zf-101",
            title: "Thunder over Gir",
            subtitle: "4K HDR • Action Drama",
            overview: "A wildlife ranger and a storm tracker race across monsoon valleys before flash floods cut off remote ridges.",
            category: .movies,
            releaseYear: 2026,
            rating: 8.7,
            durationSeconds: 6420,
            posterURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/BigBuckBunny.jpg"),
            backdropURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/BigBuckBunny.jpg"),
            streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4")
        ),
        MediaItem(
            id: "zf-102",
            title: "Orbital Relay",
            subtitle: "Season 1 • Sci-Fi Thriller",
            overview: "An autonomous deep-space relay begins broadcasting encrypted telemetry from a decommissioned research station.",
            category: .series,
            releaseYear: 2025,
            rating: 8.4,
            durationSeconds: 3180,
            posterURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ElephantsDream.jpg"),
            backdropURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ElephantsDream.jpg"),
            streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4")
        ),
        MediaItem(
            id: "zf-103",
            title: "Monsoon Lanterns",
            subtitle: "Feature • Animated Adventure",
            overview: "Two siblings follow floating paper lanterns through a quiet coastal town where spirits tend old lighthouses.",
            category: .anime,
            releaseYear: 2026,
            rating: 9.1,
            durationSeconds: 5760,
            posterURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerBlazes.jpg"),
            backdropURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerBlazes.jpg"),
            streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4")
        ),
        MediaItem(
            id: "zf-104",
            title: "Code & Silicon",
            subtitle: "Documentary • Engineering",
            overview: "Inside modern processor fabrication labs and how small engineering teams ship resilient software worldwide.",
            category: .documentaries,
            releaseYear: 2025,
            rating: 8.2,
            durationSeconds: 4020,
            posterURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerEscapes.jpg"),
            backdropURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerEscapes.jpg"),
            streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4")
        ),
        MediaItem(
            id: "zf-105",
            title: "Midnight Express Line",
            subtitle: "Feature • Mystery",
            overview: "A late-night rail dispatcher pieces together radio fragments from a train that vanished between coastal tunnels.",
            category: .movies,
            releaseYear: 2025,
            rating: 8.5,
            durationSeconds: 5100,
            posterURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerFun.jpg"),
            backdropURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerFun.jpg"),
            streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4")
        ),
        MediaItem(
            id: "zf-106",
            title: "Signal in the Salt",
            subtitle: "Limited Series • Drama",
            overview: "Across the white salt flats of Kutch, a small acoustic team records frequencies that shouldn't exist.",
            category: .series,
            releaseYear: 2026,
            rating: 8.8,
            durationSeconds: 3420,
            posterURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerJoy.jpg"),
            backdropURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/images/ForBiggerJoy.jpg"),
            streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerJoy.mp4")
        )
    ]
}
