import Observation
import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
    case discover
    case library
    case search
    case settings

    var id: String { rawValue }

    var titleKey: LocalizedStringKey {
        switch self {
        case .discover: return "tab.discover"
        case .library: return "tab.library"
        case .search: return "tab.search"
        case .settings: return "tab.settings"
        }
    }

    var systemImage: String {
        switch self {
        case .discover: return "house.fill"
        case .library: return "square.grid.2x2.fill"
        case .search: return "magnifyingglass"
        case .settings: return "slider.horizontal.3"
        }
    }
}

@Observable
final class AppState {
    var items: [MediaItem] = []
    var isLoading = false
    var errorMessage: String?
    var selectedMediaForPlayer: MediaItem?
    var selectedTab: MainTab = .discover

    var language: AppLanguage {
        didSet {
            UserDefaults.standard.set(language.rawValue, forKey: "zeusflix.ui.language")
        }
    }

    private let service = CatalogService()

    init() {
        let savedRaw = UserDefaults.standard.string(forKey: "zeusflix.ui.language") ?? "en"
        self.language = AppLanguage(rawValue: savedRaw) ?? .english
    }

    func loadCatalog(force: Bool = false) async {
        if !items.isEmpty && !force { return }
        isLoading = true
        errorMessage = nil
        do {
            items = try await service.fetchCatalog()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
