import SwiftUI

struct SkeletonCardView: View {
    @State private var pulse = false

    var body: some View {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(ZeusTheme.mist.opacity(pulse ? 0.55 : 0.85))
            .onAppear {
                withAnimation(.easeInOut(duration: 0.95).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
    }
}
