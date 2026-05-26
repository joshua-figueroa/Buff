import SwiftUI

struct PermissionView: View {
    var onGrantAccess: () -> Void
    var onOpenSettings: () -> Void
    var onRecheck: () -> Void
    var onQuit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Buff needs Accessibility permission to block input.")
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)

            Button("Grant Access…", action: onGrantAccess)
                .controlSize(.large)
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)

            Button("Open System Settings", action: onOpenSettings)
                .frame(maxWidth: .infinity)

            Button("Recheck", action: onRecheck)
                .frame(maxWidth: .infinity)

            Divider()

            Button("Quit", action: onQuit)
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    PermissionView(
        onGrantAccess: {},
        onOpenSettings: {},
        onRecheck: {},
        onQuit: {}
    )
    .frame(width: 280)
    .padding(16)
}
