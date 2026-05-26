import SwiftUI

struct OverlayCountdownView: View {
    var blocker: InputBlocker

    var body: some View {
        ZStack {
            Color.clear
            VStack(spacing: 16) {
                Text("\(blocker.remaining)")
                    .font(.system(size: 160, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)
                Text("seconds remaining")
                    .font(.system(size: 28, weight: .regular, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.7))
                Text("Wipe away! Your keyboard can't touch you now. 🧹")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    let blocker = InputBlocker()
    return OverlayCountdownView(blocker: blocker)
        .frame(width: 800, height: 600)
        .background(.black.opacity(0.55))
}
