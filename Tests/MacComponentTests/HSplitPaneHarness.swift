import AppKit
import SwiftUI

/// Hosts a view in an on-screen window and reads the HSplitPane split view back out of it.
@MainActor
final class HSplitPaneHarness {
    let window: NSWindow
    private let hostingView: NSHostingView<AnyView>

    init(width: CGFloat, height: CGFloat = 300, content: some View) {
        hostingView = NSHostingView(rootView: AnyView(content))
        window = NSWindow(
            contentRect: NSRect(x: 200, y: 200, width: width, height: height),
            styleMask: [.titled, .resizable],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.contentView = hostingView
        window.orderFrontRegardless()
    }

    func close() {
        window.orderOut(nil)
        window.contentView = nil
    }

    func settle(for duration: Duration = .milliseconds(100)) {
        let deadline = ContinuousClock.now + duration
        while ContinuousClock.now < deadline {
            RunLoop.main.run(until: Date().addingTimeInterval(0.01))
            hostingView.layoutSubtreeIfNeeded()
        }
    }

    func resize(width: CGFloat) {
        window.setContentSize(NSSize(width: width, height: window.contentLayoutRect.height))
        settle()
    }

    var splitView: NSSplitView? {
        func find(_ view: NSView) -> NSSplitView? {
            if let splitView = view as? NSSplitView {
                return splitView
            }
            for subview in view.subviews {
                if let splitView = find(subview) {
                    return splitView
                }
            }
            return nil
        }
        return find(hostingView)
    }

    var paneWidths: [CGFloat] {
        splitView?.arrangedSubviews.map(\.frame.width) ?? []
    }

    /// Drags the first divider horizontally by `offset` points with synthesized mouse events.
    func dragDivider(by offset: CGFloat) {
        guard let splitView, let leadingPane = splitView.arrangedSubviews.first else {
            return
        }

        let dividerPoint = NSPoint(
            x: leadingPane.frame.maxX + splitView.dividerThickness / 2,
            y: splitView.bounds.midY
        )
        let start = splitView.convert(dividerPoint, to: nil)
        let steps = 6
        for step in 1...steps {
            let point = NSPoint(x: start.x + offset * CGFloat(step) / CGFloat(steps), y: start.y)
            NSApp.postEvent(mouseEvent(.leftMouseDragged, at: point), atStart: false)
        }
        NSApp.postEvent(mouseEvent(.leftMouseUp, at: NSPoint(x: start.x + offset, y: start.y)), atStart: false)
        // Deliver the mouse-down to the split view itself: in a test process the window is not
        // key, and the window would spend the first click on activation instead of the drag.
        splitView.mouseDown(with: mouseEvent(.leftMouseDown, at: start))
        settle()
    }

    private func mouseEvent(_ type: NSEvent.EventType, at point: NSPoint) -> NSEvent {
        guard let event = NSEvent.mouseEvent(
            with: type,
            location: point,
            modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber,
            context: nil,
            eventNumber: 0,
            clickCount: 1,
            pressure: 1
        ) else {
            preconditionFailure("NSEvent.mouseEvent returned nil for \(type.rawValue)")
        }
        return event
    }
}
