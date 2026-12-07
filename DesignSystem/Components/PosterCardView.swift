import NukeUI
import SwiftUI

struct PosterCardView: View {
    let item: MediaItem
    let progress: WatchProgress?

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack(alignment: .bottomLeading) {
                LazyImage(url: item.posterURL) { state in
                    if let image = state.image {
                        image
                            .resizable()
                            .scaledToFill()
                    } else if state.error != nil {
                        ZStack {
                            ZeusTheme.mist.opacity(0.6)
                            Image(systemName: "film")
                                .font(.title2)
                                .foregroundStyle(ZeusTheme.muted)
                        }
                    } else {
                        SkeletonCardView()
                    }
                }
                .frame(maxWidth: .infinity)
                .aspectRatio(2 / 3, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

                // Rating pill in top-right
                VStack {
                    HStack {
                        Spacer()
                        HStack(spacing: 3) {
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundStyle(ZeusTheme.cobalt)
                            Text(String(format: "%.1f", item.rating))
                                .font(.caption2.weight(.semibold))
                                .monospacedDigit()
                                .foregroundStyle(ZeusTheme.charcoal)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(ZeusTheme.card.opacity(0.94), in: Capsule())
                        .padding(8)
                    }
                    Spacer()
                }

                // Soft / System Cobalt Progress Indicator
                if let progress, !progress.isCompleted, progress.completionRatio > 0.02 {
                    VStack(alignment: .leading, spacing: 4) {
                        SoftProgressBar(ratio: progress.completionRatio, height: 5)
                    }
                    .padding(8)
                    .background(ZeusTheme.card.opacity(0.92), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(8)
                }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ZeusTheme.charcoal)
                    .lineLimit(1)

                HStack(spacing: 5) {
                    Text(item.category.localizedKey)
                    Text("•")
                    Text(item.formattedDuration)
                        .monospacedDigit()
                }
                .font(.caption)
                .foregroundStyle(ZeusTheme.muted)
                .lineLimit(1)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
        .padding(10)
        .softCard(cornerRadius: 22, elevation: 7)
    }
}
