import SwiftUI

struct IdleView: View {
    @Binding var duration: Int
    @Binding var showOverlay: Bool
    var onStart: () -> Void
    var onQuit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Stepper(
                "Clean for \(duration)s",
                value: $duration,
                in: 5...300,
                step: 5
            )

            Toggle("Show full-screen countdown", isOn: $showOverlay)

            Button("Start", action: onStart)
                .controlSize(.large)
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
                .disabled(duration <= 0)

            Divider()

            Button("Quit", action: onQuit)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    IdleView(
        duration: .constant(30),
        showOverlay: .constant(false),
        onStart: {},
        onQuit: {}
    )
    .frame(width: 280)
    .padding(16)
}
