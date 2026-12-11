import AppKit
import SwiftUI

/// Hosts a view in an on-screen window and reads the outermost split view back out of it.
@MainActor
final class SplitPaneHarness {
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

    func resize(height: CGFloat) {
        window.setContentSize(NSSize(width: window.contentLayoutRect.width, height: height))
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

    /// Pane lengths along the split axis: widths for a vertical divider, heights otherwise.
    var paneLengths: [CGFloat] {
        guard let splitView else {
            return []
        }
        return splitView.arrangedSubviews.map { splitView.isVertical ? $0.frame.width : $0.frame.height }
    }

    /// Drags the first divider by `offset` points along the split axis in window coordinates
    /// (rightward for a vertical divider, upward otherwise) with synthesized mouse events.
    func dragDivider(by offset: CGFloat) {
        guard let splitView, let firstPane = splitView.arrangedSubviews.first else {
            return
        }

        let dividerPoint = splitView.isVertical
            ? NSPoint(x: firstPane.frame.maxX + splitView.dividerThickness / 2, y: splitView.bounds.midY)
            : NSPoint(x: splitView.bounds.midX, y: firstPane.frame.maxY + splitView.dividerThickness / 2)
        let start = splitView.convert(dividerPoint, to: nil)
        let direction = splitView.isVertical ? NSPoint(x: 1, y: 0) : NSPoint(x: 0, y: 1)
        let steps = 6
        for step in 0...steps {
            let distance = offset * CGFloat(step) / CGFloat(steps)
            let point = NSPoint(x: start.x + direction.x * distance, y: start.y + direction.y * distance)
            let type: NSEvent.EventType = step == steps ? .leftMouseUp : .leftMouseDragged
            NSApp.postEvent(mouseEvent(type, at: point), atStart: false)
        }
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
