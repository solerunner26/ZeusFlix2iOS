import NukeUI
import SwiftUI

struct HomeDiscoveryView: View {
    @Environment(AppState.self) private var appState
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var selectedCategory: MediaCategory = .all

    private var continueWatchingItems: [MediaItem] {
        let ids = progressStore.inProgressIds()
        return ids.compactMap { id in appState.items.first(where: { $0.id == id }) }
    }

    private var filteredItems: [MediaItem] {
        appState.items.filter { item in
            selectedCategory == .all || item.category == selectedCategory
        }
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        if let error = appState.errorMessage {
                            ErrorBannerView(message: error) {
                                Task { await appState.loadCatalog(force: true) }
                            }
                            .padding(.horizontal)
                        } else if appState.isLoading {
                            loadingGrid(width: proxy.size.width)
                        } else {
                            if let featured = appState.items.first {
                                featuredHeroCard(for: featured)
                                    .padding(.horizontal)
                            }

                            if !continueWatchingItems.isEmpty {
                                continueWatchingSection
                            }

                            VStack(alignment: .leading, spacing: 14) {
                                SoftSectionHeader(
                                    "section.catalog",
                                    rawText: "CATALOG",
                                    trailing: "\(filteredItems.count)"
                                )
                                .padding(.horizontal)

                                SoftCategoryTabs(selection: $selectedCategory)
                                    .padding(.horizontal)

                                if filteredItems.isEmpty {
                                    ContentUnavailableView(
                                        "empty.title",
                                        systemImage: "film.stack",
                                        description: Text("empty.description")
                                    )
                                    .padding(.top, 24)
                                } else {
                                    LazyVGrid(
                                        columns: ZeusTheme.gridColumns(
                                            for: proxy.size.width,
                                            isCompact: sizeClass == .compact
                                        ),
                                        spacing: 16
                                    ) {
                                        ForEach(filteredItems) { item in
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
                        }
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
                .background(ZeusTheme.ivory.ignoresSafeArea())
            }
            .navigationTitle("ZeusFlix")
            .toolbarBackground(ZeusTheme.ivory, for: .navigationBar)
            .navigationDestination(for: MediaItem.self) { item in
                MediaDetailView(item: item)
            }
            .refreshable {
                await appState.loadCatalog(force: true)
            }
            .task {
                await appState.loadCatalog()
            }
        }
    }

    @ViewBuilder
    private func featuredHeroCard(for item: MediaItem) -> some View {
        let saved = progressStore.progress(for: item.id)
        let isResumable = saved.map { !$0.isCompleted && $0.positionSeconds > 5 } ?? false

        VStack(alignment: .leading, spacing: 14) {
            SoftSectionHeader("section.featured", rawText: "FEATURED")

            HStack(alignment: .center, spacing: 18) {
                LazyImage(url: item.backdropURL ?? item.posterURL) { state in
                    if let image = state.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        SkeletonCardView()
                    }
                }
                .frame(width: sizeClass == .compact ? 110 : 180, height: sizeClass == .compact ? 150 : 130)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                VStack(alignment: .leading, spacing: 8) {
                    Text(item.title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(ZeusTheme.charcoal)
                        .lineLimit(2)

                    Text(item.subtitle)
                        .font(.caption)
                        .foregroundStyle(ZeusTheme.muted)
                        .lineLimit(1)

                    if let saved, isResumable {
                        HStack(spacing: 8) {
                            SoftProgressBar(ratio: saved.completionRatio, height: 6)
                            Text("\(saved.completionPercent)%")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(ZeusTheme.muted)
                                .monospacedDigit()
                        }
                    }

                    HStack(spacing: 10) {
                        Button {
                            appState.selectedMediaForPlayer = item
                        } label: {
                            Label(
                                isResumable ? "action.resume" : "action.play_now",
                                systemImage: "play.fill"
                            )
                        }
                        .buttonStyle(SoftPillButtonStyle(variant: .primary))

                        NavigationLink(value: item) {
                            Text("action.details")
                        }
                        .buttonStyle(SoftPillButtonStyle(variant: .secondary))
                    }
                    .padding(.top, 2)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(18)
        .softCard(cornerRadius: 24, elevation: 9)
    }

    private var continueWatchingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SoftSectionHeader("section.continue_watching", rawText: "CONTINUE WATCHING")
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(continueWatchingItems) { item in
                        if let progress = progressStore.progress(for: item.id) {
                            NavigationLink(value: item) {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text(item.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(ZeusTheme.charcoal)
                                            .lineLimit(1)
                                        Spacer()
                                        Text("\(progress.completionPercent)%")
                                            .font(.caption.weight(.semibold))
                                            .foregroundStyle(ZeusTheme.cobalt)
                                            .monospacedDigit()
                                    }

                                    SoftProgressBar(ratio: progress.completionRatio, height: 7)

                                    Text(item.formattedDuration)
                                        .font(.caption2)
                                        .foregroundStyle(ZeusTheme.muted)
                                        .monospacedDigit()
                                }
                                .padding(14)
                                .frame(width: 240)
                                .softCard(cornerRadius: 20, elevation: 6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 6)
            }
        }
    }

    @ViewBuilder
    private func loadingGrid(width: CGFloat) -> some View {
        LazyVGrid(
            columns: ZeusTheme.gridColumns(
                for: width,
                isCompact: sizeClass == .compact
            ),
            spacing: 16
        ) {
            ForEach(0..<6, id: \.self) { _ in
                SkeletonCardView()
                    .aspectRatio(2 / 3, contentMode: .fit)
                    .padding(10)
                    .softCard(cornerRadius: 22, elevation: 6)
            }
        }
        .padding(.horizontal)
    }
}
