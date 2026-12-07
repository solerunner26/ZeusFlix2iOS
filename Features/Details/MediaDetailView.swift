import NukeUI
import SwiftUI

struct MediaDetailView: View {
    let item: MediaItem
    @Environment(AppState.self) private var appState
    @Environment(ProgressStore.self) private var progressStore

    private var savedProgress: WatchProgress? {
        progressStore.progress(for: item.id)
    }

    private var isResumable: Bool {
        guard let p = savedProgress else { return false }
        return !p.isCompleted && p.positionSeconds > 5
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Hero Artwork Card
                LazyImage(url: item.backdropURL ?? item.posterURL) { state in
                    if let image = state.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else {
                        SkeletonCardView()
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .padding(10)
                .softCard(cornerRadius: 26, elevation: 9)

                // Title & Metadata
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.title)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(ZeusTheme.charcoal)

                    HStack(spacing: 10) {
                        Text(item.subtitle)
                        Text("•")
                        Text("\(item.releaseYear)")
                            .monospacedDigit()
                        Text("•")
                        Text(item.formattedDuration)
                            .monospacedDigit()
                        Text("•")
                        Label(String(format: "%.1f", item.rating), systemImage: "star.fill")
                            .foregroundStyle(ZeusTheme.cobalt)
                            .monospacedDigit()
                    }
                    .font(.subheadline)
                    .foregroundStyle(ZeusTheme.muted)
                }

                // Resume Progress Card (when partially watched)
                if let p = savedProgress, isResumable {
                    VStack(alignment: .leading, spacing: 8) {
                        SoftSectionHeader(
                            "section.progress",
                            rawText: "PROGRESS",
                            trailing: "\(p.completionPercent)%"
                        )
                        SoftProgressBar(ratio: p.completionRatio, height: 8)
                    }
                    .padding(16)
                    .softCard(cornerRadius: 20, elevation: 6)
                }

                // Primary Play / Resume Action
                Button {
                    appState.selectedMediaForPlayer = item
                } label: {
                    HStack {
                        Image(systemName: "play.fill")
                        if let p = savedProgress, isResumable {
                            let mins = Int(p.positionSeconds) / 60
                            Text("action.resume_at \(mins)")
                        } else {
                            Text("action.play_now")
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(SoftPillButtonStyle(variant: .primary))

                // Overview Card
                VStack(alignment: .leading, spacing: 10) {
                    SoftSectionHeader("section.overview", rawText: "OVERVIEW")
                    Text(item.overview)
                        .font(.body)
                        .foregroundStyle(ZeusTheme.charcoal)
                        .lineSpacing(5)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .softCard(cornerRadius: 22, elevation: 7)
            }
            .padding()
        }
        .background(ZeusTheme.ivory.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}
