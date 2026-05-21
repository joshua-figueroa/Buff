import AppKit
import ApplicationServices
import Observation
import SwiftUI

@Observable
@MainActor
final class InputBlocker {
    var isBlocking = false
    var remaining = 0
    var hasAccessibility = false
    var isOverlayShowing = false

    fileprivate private(set) var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var timer: Timer?
    private var overlayWindow: NSWindow?
    private var terminationObserver: (any NSObjectProtocol)?

    init() {
        refreshAccessibility()
        terminationObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.willTerminateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.internalStop() }
        }
    }

    // MARK: - Accessibility

    func refreshAccessibility() {
        hasAccessibility = AXIsProcessTrusted()
    }

    func requestAccessibility() {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        hasAccessibility = AXIsProcessTrustedWithOptions(opts)
    }

    func openAccessibilitySettings() {
        guard let url = URL(string:
            "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        else { return }
        NSWorkspace.shared.open(url)
    }

    // MARK: - Public API

    func start(seconds: Int, showOverlay: Bool) {
        guard seconds > 0, !isBlocking else { return }
        refreshAccessibility()
        guard hasAccessibility else { return }

        let mask: CGEventMask = [
            CGEventType.keyDown, .keyUp, .flagsChanged,
            .leftMouseDown, .leftMouseUp, .leftMouseDragged,
            .rightMouseDown, .rightMouseUp, .rightMouseDragged,
            .otherMouseDown, .otherMouseUp, .otherMouseDragged,
            .mouseMoved, .scrollWheel
        ].reduce(CGEventMask(0)) { acc, t in acc | (CGEventMask(1) << t.rawValue) }

        let tapCallback: CGEventTapCallBack = { _, type, event, userInfo in
            guard let ptr = userInfo else { return Unmanaged.passUnretained(event) }
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                MainActor.assumeIsolated {
                    let b = Unmanaged<InputBlocker>.fromOpaque(ptr).takeUnretainedValue()
                    if let tap = b.eventTap { CGEvent.tapEnable(tap: tap, enable: true) }
                }
                return Unmanaged.passUnretained(event)
            }
            return nil
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: tapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else { return }

        let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), src, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        eventTap = tap
        runLoopSource = src
        remaining = seconds
        isBlocking = true

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if self.remaining > 1 {
                    self.remaining -= 1
                } else {
                    self.internalStop()
                }
            }
        }

        if showOverlay { presentOverlay() }
    }

    func cancel() { internalStop() }

    // MARK: - Teardown

    private func internalStop() {
        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
            if let src = runLoopSource {
                CFRunLoopRemoveSource(CFRunLoopGetMain(), src, .commonModes)
            }
            CFMachPortInvalidate(tap)
        }
        eventTap = nil
        runLoopSource = nil

        timer?.invalidate()
        timer = nil

        // Detach SwiftUI before closing so no queued render hits a deallocating NSHostingView
        overlayWindow?.contentView = nil
        overlayWindow?.close()
        overlayWindow = nil
        isOverlayShowing = false

        isBlocking = false
        remaining = 0
    }

    // MARK: - Overlay

    private func presentOverlay() {
        guard let screen = NSScreen.main else { return }

        let win = NSWindow(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        // CRITICAL: this initializer defaults to isReleasedWhenClosed=true, which
        // double-releases the window when ARC also releases it (objc_release crash).
        win.isReleasedWhenClosed = false
        win.level = .screenSaver
        win.isOpaque = false
        win.backgroundColor = NSColor.black.withAlphaComponent(0.55)
        win.hasShadow = false
        win.ignoresMouseEvents = true
        win.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        win.contentView = NSHostingView(rootView: OverlayCountdown(blocker: self))
        win.orderFrontRegardless()
        overlayWindow = win
        isOverlayShowing = true
    }

    // MARK: - Test hooks (exposed only for unit tests; do not call from app code)

    func _test_presentOverlay() { presentOverlay() }
    func _test_teardownOverlay() {
        overlayWindow?.contentView = nil
        overlayWindow?.close()
        overlayWindow = nil
        isOverlayShowing = false
    }
    var _test_overlayWindow: NSWindow? { overlayWindow }
}

// MARK: - Full-screen countdown overlay

private struct OverlayCountdown: View {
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
