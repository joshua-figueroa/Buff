import SwiftUI

extension Color {
    static let red = Color(red: 0.78, green: 0.04, blue: 0.10)
}

struct ContentView: View {
    var blocker: InputBlocker
    @AppStorage("durationSeconds") private var duration = 30
    @AppStorage("showOverlay") private var showOverlay = false

    var body: some View {
        Group {
            if blocker.isBlocking {
                blockingView
            } else if blocker.hasAccessibility {
                idleView
            } else {
                permissionView
            }
        }
        .frame(width: 280)
        .padding(16)
    }

    // MARK: - States

    private var blockingView: some View {
        VStack(spacing: 12) {
            if blocker.isOverlayShowing {
                Text("Countdown showing on screen.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Text("\(blocker.remaining)")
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

    private var idleView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Stepper(
                "Clean for \(duration)s",
                value: $duration,
                in: 5...300,
                step: 5
            )

            Toggle("Show full-screen countdown", isOn: $showOverlay)

            Button("Start") {
                blocker.start(seconds: duration, showOverlay: showOverlay)
            }
            .controlSize(.large)
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
            .disabled(duration <= 0)

            Divider()

            Button("Quit") { NSApplication.shared.terminate(nil) }
                .foregroundStyle(.secondary)
        }
    }

    private var permissionView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Buff needs Accessibility permission to block input.")
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)

            Button("Grant Access…") { blocker.requestAccessibility() }
                .controlSize(.large)
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)

            Button("Open System Settings") { blocker.openAccessibilitySettings() }
                .frame(maxWidth: .infinity)

            Button("Recheck") { blocker.refreshAccessibility() }
                .frame(maxWidth: .infinity)

            Divider()

            Button("Quit") { NSApplication.shared.terminate(nil) }
                .foregroundStyle(.secondary)
        }
    }
}
