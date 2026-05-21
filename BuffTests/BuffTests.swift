import Testing
import AppKit
@testable import Buff

@MainActor
struct InputBlockerLifecycleTests {

    // MARK: - Initial state

    @Test func initialStateIsIdle() {
        let blocker = InputBlocker()
        #expect(blocker.isBlocking == false)
        #expect(blocker.remaining == 0)
    }

    // MARK: - Guarded start paths (don't require Accessibility permission)

    @Test func startWithZeroSecondsDoesNothing() {
        let blocker = InputBlocker()
        blocker.start(seconds: 0, showOverlay: false)
        #expect(blocker.isBlocking == false)
        #expect(blocker.remaining == 0)
    }

    @Test func startWithNegativeSecondsDoesNothing() {
        let blocker = InputBlocker()
        blocker.start(seconds: -10, showOverlay: false)
        #expect(blocker.isBlocking == false)
        #expect(blocker.remaining == 0)
    }

    @Test func startWithoutAccessibilityDoesNothing() {
        let blocker = InputBlocker()
        guard !blocker.hasAccessibility else { return }
        blocker.start(seconds: 10, showOverlay: false)
        #expect(blocker.isBlocking == false)
        #expect(blocker.remaining == 0)
    }

    // MARK: - Cancel safety (the failure mode that left input blocked)

    @Test func cancelWhenIdleIsSafe() {
        let blocker = InputBlocker()
        blocker.cancel()
        #expect(blocker.isBlocking == false)
        #expect(blocker.remaining == 0)
    }

    @Test func multipleCancelsAreSafe() {
        let blocker = InputBlocker()
        for _ in 0..<10 { blocker.cancel() }
        #expect(blocker.isBlocking == false)
    }

    @Test func refreshAccessibilityDoesNotStartBlock() {
        let blocker = InputBlocker()
        blocker.refreshAccessibility()
        #expect(blocker.isBlocking == false)
    }
}

// MARK: - Overlay window lifecycle
//
// These tests exercise the create/teardown cycle in isolation. They guard
// against the original objc_release double-free crash: NSWindow defaults
// to isReleasedWhenClosed=true, which conflicts with ARC ownership.

@MainActor
struct OverlayWindowTests {

    @Test func createAndDestroyOverlay() {
        let blocker = InputBlocker()
        blocker._test_presentOverlay()
        #expect(blocker._test_overlayWindow != nil)
        blocker._test_teardownOverlay()
        #expect(blocker._test_overlayWindow == nil)
    }

    /// Regression: NSWindow(contentRect:...) defaults to isReleasedWhenClosed=true,
    /// which double-releases when ARC also drops the strong ref → objc_release crash.
    @Test func overlayWindowIsNotReleasedOnClose() {
        let blocker = InputBlocker()
        blocker._test_presentOverlay()
        #expect(blocker._test_overlayWindow?.isReleasedWhenClosed == false)
        blocker._test_teardownOverlay()
    }

    @Test func multipleTeardownsAreSafe() {
        let blocker = InputBlocker()
        blocker._test_presentOverlay()
        blocker._test_teardownOverlay()
        blocker._test_teardownOverlay()
        blocker._test_teardownOverlay()
        #expect(blocker._test_overlayWindow == nil)
    }

    @Test func teardownWithoutPresentIsSafe() {
        let blocker = InputBlocker()
        blocker._test_teardownOverlay()
        #expect(blocker._test_overlayWindow == nil)
    }

    @Test func repeatedPresentTeardownCycles() {
        // Catches any retain leak or use-after-free across many cycles.
        let blocker = InputBlocker()
        for _ in 0..<50 {
            blocker._test_presentOverlay()
            blocker._test_teardownOverlay()
        }
        #expect(blocker._test_overlayWindow == nil)
    }
}
