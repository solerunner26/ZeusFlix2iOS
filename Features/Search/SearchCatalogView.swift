import SwiftUI

struct SearchCatalogView: View {
    @Environment(AppState.self) private var appState
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var query = ""
    @State private var selectedCategory: MediaCategory = .all

    private var results: [MediaItem] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return appState.items.filter { item in
            let matchesCat = selectedCategory == .all || item.category == selectedCategory
            let matchesQuery = trimmed.isEmpty
                || item.title.localizedCaseInsensitiveContains(trimmed)
                || item.subtitle.localizedCaseInsensitiveContains(trimmed)
                || item.overview.localizedCaseInsensitiveContains(trimmed)
            return matchesCat && matchesQuery
        }
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        SoftSearchField(text: $query, prompt: "search.prompt")
                            .padding(.horizontal)

                        SoftCategoryTabs(selection: $selectedCategory)
                            .padding(.horizontal)

                        if results.isEmpty {
                            ContentUnavailableView {
                                Label("empty.title", systemImage: "magnifyingglass")
                            } description: {
                                Text("empty.description")
                            } actions: {
                                Button("action.reset_filters") {
                                    query = ""
                                    selectedCategory = .all
                                }
                                .buttonStyle(SoftPillButtonStyle(variant: .secondary))
                            }
                            .padding(.top, 32)
                        } else {
                            LazyVGrid(
                                columns: ZeusTheme.gridColumns(
                                    for: proxy.size.width,
                                    isCompact: sizeClass == .compact
                                ),
                                spacing: 16
                            ) {
                                ForEach(results) { item in
                                    NavigationLink(value: item) {
                                        PosterCardView(
                                            item: item,
                                            progress: progressStore.progress(for: item.id)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.vertical, 12)
                }
                .background(ZeusTheme.ivory.ignoresSafeArea())
            }
            .navigationTitle("tab.search")
            .navigationDestination(for: MediaItem.self) { item in
                MediaDetailView(item: item)
            }
            .task {
                await appState.loadCatalog()
            }
        }
    }
}
