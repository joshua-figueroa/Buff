import SwiftUI

struct BlockingView: View {
    var remaining: Int
    var isOverlayShowing: Bool

    var body: some View {
        VStack(spacing: 12) {
            if isOverlayShowing {
                Text("Countdown showing on screen.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Text("\(remaining)")
                    .font(.system(size: 64, weight: .semibold, design: .monospaced))
                    .frame(minWidth: 120)

                Text("Wipe away! Your keyboard can't touch you now. 🧹")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview("Counting down") {
    BlockingView(remaining: 17, isOverlayShowing: false)
        .frame(width: 280)
        .padding(16)
}

#Preview("Overlay active") {
    BlockingView(remaining: 17, isOverlayShowing: true)
        .frame(width: 280)
        .padding(16)
}
