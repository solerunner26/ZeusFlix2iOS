import SwiftUI

struct LibraryCatalogView: View {
    @Environment(AppState.self) private var appState
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var selectedCategory: MediaCategory = .all
    @State private var sortOption: CatalogSortOption = .featured

    private var sortedItems: [MediaItem] {
        let filtered = appState.items.filter {
            selectedCategory == .all || $0.category == selectedCategory
        }
        switch sortOption {
        case .featured:
            return filtered
        case .title:
            return filtered.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .rating:
            return filtered.sorted { $0.rating > $1.rating }
        case .year:
            return filtered.sorted { $0.releaseYear > $1.releaseYear }
        }
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        HStack {
                            SoftCategoryTabs(selection: $selectedCategory)
                            Spacer()
                            Menu {
                                Picker("Sort", selection: $sortOption) {
                                    ForEach(CatalogSortOption.allCases) { option in
                                        Text(option.rawValue).tag(option)
                                    }
                                }
                            } label: {
                                Label(sortOption.rawValue, systemImage: "arrow.up.arrow.down")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(ZeusTheme.charcoal)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .softCard(cornerRadius: 16, elevation: 4)
                            }
                        }
                        .padding(.horizontal)

                        if sortedItems.isEmpty {
                            ContentUnavailableView(
                                "empty.title",
                                systemImage: "rectangle.stack",
                                description: Text("empty.description")
                            )
                            .padding(.top, 36)
                        } else {
                            LazyVGrid(
                                columns: ZeusTheme.gridColumns(
                                    for: proxy.size.width,
                                    isCompact: sizeClass == .compact
                                ),
                                spacing: 16
                            ) {
                                ForEach(sortedItems) { item in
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
            .navigationTitle("tab.library")
            .navigationDestination(for: MediaItem.self) { item in
                MediaDetailView(item: item)
            }
            .task {
                await appState.loadCatalog()
            }
        }
    }
}
