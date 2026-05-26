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
                BlockingView(
                    remaining: blocker.remaining,
                    isOverlayShowing: blocker.isOverlayShowing
                )
            } else if blocker.hasAccessibility {
                IdleView(
                    duration: $duration,
                    showOverlay: $showOverlay,
                    onStart: { blocker.start(seconds: duration, showOverlay: showOverlay) },
                    onQuit: { NSApplication.shared.terminate(nil) }
                )
            } else {
                PermissionView(
                    onGrantAccess: { blocker.requestAccessibility() },
                    onOpenSettings: { blocker.openAccessibilitySettings() },
                    onRecheck: { blocker.refreshAccessibility() },
                    onQuit: { NSApplication.shared.terminate(nil) }
                )
            }
        }
        .frame(width: 280)
        .padding(16)
    }
}
