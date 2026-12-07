import AVKit
import SwiftUI

struct VideoPlayerView: View {
    let item: MediaItem
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.dismiss) private var dismiss
    @State private var manager = VideoPlayerManager()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let error = manager.errorMessage {
                VStack(spacing: 18) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.largeTitle)
                        .foregroundStyle(ZeusTheme.cobalt)
                    Text("player.error_title")
                        .font(.title2.bold())
                        .foregroundStyle(ZeusTheme.charcoal)
                    Text(error)
                        .font(.body)
                        .foregroundStyle(ZeusTheme.muted)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button("action.retry") {
                            manager.load(item: item, progressStore: progressStore)
                        }
                        .buttonStyle(SoftPillButtonStyle(variant: .primary))

                        Button("action.done") {
                            dismiss()
                        }
                        .buttonStyle(SoftPillButtonStyle(variant: .secondary))
                    }
                }
                .padding(24)
                .frame(maxWidth: 420)
                .softCard(cornerRadius: 24, elevation: 10)
                .padding()
            } else if let player = manager.player {
                VideoPlayer(player: player)
                    .ignoresSafeArea()
            } else {
                ProgressView("player.preparing")
                    .tint(.white)
                    .foregroundStyle(.white)
            }

            if manager.errorMessage == nil {
                VStack {
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Label("action.done", systemImage: "xmark.circle.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(ZeusTheme.charcoal)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(ZeusTheme.card.opacity(0.92), in: Capsule())
                        }
                        .padding()

                        Spacer()
                    }
                    Spacer()
                }
            }
        }
        .onAppear {
            manager.load(item: item, progressStore: progressStore)
        }
        .onDisappear {
            manager.cleanup()
        }
    }
}
