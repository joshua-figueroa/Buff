# Buff

A small macOS menu bar app that temporarily blocks all keyboard and trackpad input so you can wipe your screen and keys without triggering anything.

## Requirements

- macOS 15 or later
- Accessibility permission (required for the global event tap)

## Usage

Click the menu bar icon, pick a duration with the stepper, and hit **Start**. Input is blocked for the chosen duration and auto-releases when the timer hits zero. Cancel mid-block from the popover if you change your mind.

Optionally, enable **Show full-screen countdown** for a translucent overlay that displays the remaining time across the whole screen.

The first time you run it, macOS will ask you to grant Accessibility permission. The popover provides a button that jumps straight to the right pane in System Settings.

## Building

Open `Buff.xcodeproj` in Xcode 26 and build the `Buff` scheme. No third-party dependencies.

The target is unsandboxed (`ENABLE_APP_SANDBOX = NO`) because `CGEvent.tapCreate` with `.cgSessionEventTap` does not work inside the sandbox. Ship as a Developer ID notarized build, not via the Mac App Store.

`INFOPLIST_KEY_LSUIElement = YES` makes the app a status-bar-only accessory — no Dock icon, no main window.

## Architecture

Three source files:

- `BuffApp.swift` — `@main` entry point. Hosts the `MenuBarExtra` scene.
- `InputBlocker.swift` — `@Observable` `@MainActor` class that owns the CGEvent tap, the countdown timer, the accessibility checks, and the full-screen overlay window.
- `ContentView.swift` — the popover UI (three states: no permission, idle, blocking).

### How the block works

The tap is installed at `.cgSessionEventTap` with `.headInsertEventTap` and a mask covering `keyDown`, `keyUp`, `flagsChanged`, all mouse down/up/dragged variants, `mouseMoved`, and `scrollWheel`. The callback returns `nil` for every matched event, swallowing it. `tapDisabledByTimeout` and `tapDisabledByUserInput` re-enable the tap so blocking survives heavy event traffic.

A repeating `Timer` is the source of truth for the countdown. `start(seconds:showOverlay:)` is the only public entry point and requires `seconds > 0`; there is no indefinite-block path. Input is guaranteed to release on a finite deadline, so the worst-case failure is a short pause, not a hard reboot.

### Overlay window

The optional overlay is an `NSWindow` at `NSWindow.Level.screenSaver`, borderless, translucent black, mouse-event ignoring, and added to all spaces. Its content is a SwiftUI view rendered through `NSHostingView` that observes the same `InputBlocker` instance for the countdown.

## Tests

```
xcodebuild test -project Buff.xcodeproj -scheme Buff -destination 'platform=macOS'
```

The suite covers the lifecycle methods (`start` guards, `cancel` safety, accessibility helpers) and the overlay window create/teardown cycle.

## License

MIT.
