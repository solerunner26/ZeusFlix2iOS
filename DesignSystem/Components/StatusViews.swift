import SwiftUI

/// Notification-style error banner modeled after the Notification card in the Soft / System study.
struct ErrorBannerView: View {
    let title: LocalizedStringKey
    let message: String
    let onRetry: () -> Void

    init(
        title: LocalizedStringKey = "error.title",
        message: String,
        onRetry: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.onRetry = onRetry
    }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(ZeusTheme.cobalt.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "wifi.exclamationmark")
                    .font(.headline)
                    .foregroundStyle(ZeusTheme.cobalt)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ZeusTheme.charcoal)
                Text(message)
                    .font(.caption)
                    .foregroundStyle(ZeusTheme.muted)
                    .lineLimit(2)
            }

            Spacer(minLength: 8)

            Button("action.retry", action: onRetry)
                .buttonStyle(SoftPillButtonStyle(variant: .primary))
        }
        .padding(16)
        .softCard(cornerRadius: 20, elevation: 6)
    }
}

struct SoftNotificationBanner: View {
    let icon: String
    let title: String
    let subtitle: String
    var onDismiss: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(ZeusTheme.cobalt.opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: icon)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ZeusTheme.cobalt)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(ZeusTheme.charcoal)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(ZeusTheme.muted)
            }

            Spacer()

            if let onDismiss {
                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(ZeusTheme.muted)
                        .padding(8)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .softCard(cornerRadius: 20, elevation: 6)
    }
}
