import AppKit
import SwiftUI

public struct HSplitPane<Content: View>: View {
    @Environment(\.hSplitPaneInitialLeadingPaneWidth) private var initialLeadingPaneWidth
    @Environment(\.hSplitPaneInitialTrailingPaneWidth) private var initialTrailingPaneWidth
    @Environment(\.hSplitPaneMinimumLeadingPaneWidth) private var minimumLeadingPaneWidth
    @Environment(\.hSplitPaneMinimumTrailingPaneWidth) private var minimumTrailingPaneWidth
    @Environment(\.hSplitPaneMaximumLeadingPaneWidth) private var maximumLeadingPaneWidth
    @Environment(\.hSplitPaneMaximumTrailingPaneWidth) private var maximumTrailingPaneWidth
    @Environment(\.hSplitPaneDividerDragStripWidth) private var dividerDragStripWidth

    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        Group(subviews: content) { subviews in
            HSplitPaneTransition(
                trailingPanePresentation: subviews.count > 1 ? 1 : 0,
                configuration: HSplitPaneConfiguration(
                    initialLeadingPaneWidth: initialLeadingPaneWidth,
                    initialTrailingPaneWidth: initialTrailingPaneWidth,
                    minimumLeadingPaneWidth: minimumLeadingPaneWidth,
                    minimumTrailingPaneWidth: minimumTrailingPaneWidth,
                    maximumLeadingPaneWidth: maximumLeadingPaneWidth,
                    maximumTrailingPaneWidth: maximumTrailingPaneWidth,
                    dividerDragStripWidth: dividerDragStripWidth
                ),
                paneIDs: subviews.map { AnyHashable($0.id) },
                panes: subviews.map { AnyView($0) }
            )
        }
    }
}

/// Interpolates the trailing pane presentation so that showing or hiding the trailing
/// pane follows the current transaction's animation frame by frame.
private struct HSplitPaneTransition: View, Animatable {
    var trailingPanePresentation: Double
    let configuration: HSplitPaneConfiguration
    let paneIDs: [AnyHashable]
    let panes: [AnyView]

    nonisolated var animatableData: Double {
        get { trailingPanePresentation }
        set { trailingPanePresentation = newValue }
    }

    var body: some View {
        HSplitPaneRepresentable(
            configuration: configuration,
            paneIDs: paneIDs,
            panes: panes,
            trailingPanePresentation: min(max(trailingPanePresentation, 0), 1)
        )
    }
}

public extension View {
    func leadingPaneWidth(_ width: CGFloat) -> some View {
        environment(\.hSplitPaneInitialLeadingPaneWidth, width)
    }

    func leadingPaneWidth(_ width: CGFloat, minimum minimumWidth: CGFloat) -> some View {
        leadingPaneWidth(width)
            .leadingPaneWidth(minimum: minimumWidth)
    }

    func leadingPaneWidth(_ width: CGFloat, maximum maximumWidth: CGFloat) -> some View {
        leadingPaneWidth(width)
            .leadingPaneWidth(maximum: maximumWidth)
    }

    func leadingPaneWidth(_ width: CGFloat, minimum minimumWidth: CGFloat, maximum maximumWidth: CGFloat) -> some View {
        leadingPaneWidth(width)
            .leadingPaneWidth(minimum: minimumWidth)
            .leadingPaneWidth(maximum: maximumWidth)
    }

    func trailingPaneWidth(_ width: CGFloat) -> some View {
        environment(\.hSplitPaneInitialTrailingPaneWidth, width)
    }

    func trailingPaneWidth(_ width: CGFloat, minimum minimumWidth: CGFloat) -> some View {
        trailingPaneWidth(width)
            .trailingPaneWidth(minimum: minimumWidth)
    }

    func trailingPaneWidth(_ width: CGFloat, maximum maximumWidth: CGFloat) -> some View {
        trailingPaneWidth(width)
            .trailingPaneWidth(maximum: maximumWidth)
    }

    func trailingPaneWidth(_ width: CGFloat, minimum minimumWidth: CGFloat, maximum maximumWidth: CGFloat) -> some View {
        trailingPaneWidth(width)
            .trailingPaneWidth(minimum: minimumWidth)
            .trailingPaneWidth(maximum: maximumWidth)
    }

    func leadingPaneWidth(minimum width: CGFloat) -> some View {
        environment(\.hSplitPaneMinimumLeadingPaneWidth, width)
    }

    func leadingPaneWidth(minimum minimumWidth: CGFloat, maximum maximumWidth: CGFloat) -> some View {
        leadingPaneWidth(minimum: minimumWidth)
            .leadingPaneWidth(maximum: maximumWidth)
    }

    func trailingPaneWidth(minimum width: CGFloat) -> some View {
        environment(\.hSplitPaneMinimumTrailingPaneWidth, width)
    }

    func trailingPaneWidth(minimum minimumWidth: CGFloat, maximum maximumWidth: CGFloat) -> some View {
        trailingPaneWidth(minimum: minimumWidth)
            .trailingPaneWidth(maximum: maximumWidth)
    }

    func leadingPaneWidth(maximum width: CGFloat) -> some View {
        environment(\.hSplitPaneMaximumLeadingPaneWidth, width)
    }

    func trailingPaneWidth(maximum width: CGFloat) -> some View {
        environment(\.hSplitPaneMaximumTrailingPaneWidth, width)
    }

    func dividerDragStrip(width: CGFloat) -> some View {
        environment(\.hSplitPaneDividerDragStripWidth, width)
    }
}

private struct HSplitPaneConfiguration: Sendable {
    var initialLeadingPaneWidth: CGFloat?
    var initialTrailingPaneWidth: CGFloat?
    var minimumLeadingPaneWidth: CGFloat
    var minimumTrailingPaneWidth: CGFloat
    var maximumLeadingPaneWidth: CGFloat
    var maximumTrailingPaneWidth: CGFloat
    var dividerDragStripWidth: CGFloat

    init(
        initialLeadingPaneWidth: CGFloat? = nil,
        initialTrailingPaneWidth: CGFloat? = nil,
        minimumLeadingPaneWidth: CGFloat = 200,
        minimumTrailingPaneWidth: CGFloat = 80,
        maximumLeadingPaneWidth: CGFloat = .infinity,
        maximumTrailingPaneWidth: CGFloat = .infinity,
        dividerDragStripWidth: CGFloat = 8
    ) {
        self.initialLeadingPaneWidth = initialLeadingPaneWidth
        self.initialTrailingPaneWidth = initialTrailingPaneWidth
        self.minimumLeadingPaneWidth = minimumLeadingPaneWidth
        self.minimumTrailingPaneWidth = minimumTrailingPaneWidth
        self.maximumLeadingPaneWidth = max(maximumLeadingPaneWidth, minimumLeadingPaneWidth)
        self.maximumTrailingPaneWidth = max(maximumTrailingPaneWidth, minimumTrailingPaneWidth)
        self.dividerDragStripWidth = dividerDragStripWidth
    }
}

private struct HSplitPaneInitialLeadingPaneWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

private struct HSplitPaneInitialTrailingPaneWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

private struct HSplitPaneMinimumLeadingPaneWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 200
}

private struct HSplitPaneMinimumTrailingPaneWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 80
}

private struct HSplitPaneMaximumLeadingPaneWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = .infinity
}

private struct HSplitPaneMaximumTrailingPaneWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = .infinity
}

private struct HSplitPaneDividerDragStripWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 8
}

private extension EnvironmentValues {
    var hSplitPaneInitialLeadingPaneWidth: CGFloat? {
        get { self[HSplitPaneInitialLeadingPaneWidthKey.self] }
        set { self[HSplitPaneInitialLeadingPaneWidthKey.self] = newValue }
    }

    var hSplitPaneInitialTrailingPaneWidth: CGFloat? {
        get { self[HSplitPaneInitialTrailingPaneWidthKey.self] }
        set { self[HSplitPaneInitialTrailingPaneWidthKey.self] = newValue }
    }

    var hSplitPaneMinimumLeadingPaneWidth: CGFloat {
        get { self[HSplitPaneMinimumLeadingPaneWidthKey.self] }
        set { self[HSplitPaneMinimumLeadingPaneWidthKey.self] = newValue }
    }

    var hSplitPaneMinimumTrailingPaneWidth: CGFloat {
        get { self[HSplitPaneMinimumTrailingPaneWidthKey.self] }
        set { self[HSplitPaneMinimumTrailingPaneWidthKey.self] = newValue }
    }

    var hSplitPaneMaximumLeadingPaneWidth: CGFloat {
        get { self[HSplitPaneMaximumLeadingPaneWidthKey.self] }
        set { self[HSplitPaneMaximumLeadingPaneWidthKey.self] = newValue }
    }

    var hSplitPaneMaximumTrailingPaneWidth: CGFloat {
        get { self[HSplitPaneMaximumTrailingPaneWidthKey.self] }
        set { self[HSplitPaneMaximumTrailingPaneWidthKey.self] = newValue }
    }

    var hSplitPaneDividerDragStripWidth: CGFloat {
        get { self[HSplitPaneDividerDragStripWidthKey.self] }
        set { self[HSplitPaneDividerDragStripWidthKey.self] = newValue }
    }
}

private struct HSplitPaneRepresentable: NSViewRepresentable {
    let configuration: HSplitPaneConfiguration
    let paneIDs: [AnyHashable]
    let panes: [AnyView]
    let trailingPanePresentation: Double

    func makeNSView(context: Context) -> NSSplitView {
        let splitView = HSplitPaneSplitView()
        splitView.isVertical = true
        splitView.dividerStyle = .thin
        splitView.delegate = context.coordinator
        splitView.layoutHandler = { [weak coordinator = context.coordinator] splitView in
            coordinator?.applyPaneWidthConstraints(to: splitView)
        }
        context.coordinator.configuration = configuration
        context.coordinator.reconcilePanes(
            in: splitView,
            paneIDs: paneIDs,
            panes: panes,
            trailingPanePresentation: trailingPanePresentation
        )
        return splitView
    }

    func updateNSView(_ splitView: NSSplitView, context: Context) {
        context.coordinator.update(configuration: configuration)
        context.coordinator.reconcilePanes(
            in: splitView,
            paneIDs: paneIDs,
            panes: panes,
            trailingPanePresentation: trailingPanePresentation
        )
        context.coordinator.applyPaneWidthConstraints(to: splitView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(configuration: configuration)
    }

    final class Coordinator: NSObject, NSSplitViewDelegate {
        var configuration: HSplitPaneConfiguration
        private var isApplyingPaneWidthConstraints = false
        // Identities of the mounted panes, in arranged order. While the trailing pane
        // collapses, its identity stays here although its child is gone.
        private var mountedPaneIDs: [AnyHashable] = []
        private var isTrailingPaneCollapsing = false
        // 0 while the trailing pane is hidden, 1 while it is shown.
        private var trailingPanePresentation: Double = 1
        // The trailing pane width that survives split view resizes and hide/show cycles.
        // Only the initial layout and user divider drags change it.
        private var preservedTrailingPaneWidth: CGFloat?

        init(configuration: HSplitPaneConfiguration) {
            self.configuration = configuration
        }

        func update(configuration: HSplitPaneConfiguration) {
            if self.configuration.initialLeadingPaneWidth != configuration.initialLeadingPaneWidth ||
                self.configuration.initialTrailingPaneWidth != configuration.initialTrailingPaneWidth {
                preservedTrailingPaneWidth = nil
            }

            self.configuration = configuration
        }

        @MainActor
        func reconcilePanes(
            in splitView: NSSplitView,
            paneIDs: [AnyHashable],
            panes: [AnyView],
            trailingPanePresentation: Double
        ) {
            self.trailingPanePresentation = trailingPanePresentation
            let visiblePaneIDs = isTrailingPaneCollapsing
                ? Array(mountedPaneIDs.dropLast())
                : mountedPaneIDs

            if paneIDs == visiblePaneIDs {
                updateRootViews(of: splitView, with: panes)
            } else if isTrailingPaneCollapsing,
                      paneIDs.count == 2,
                      Array(paneIDs.dropLast()) == visiblePaneIDs {
                // The trailing pane comes back while it is still collapsing: reuse its host.
                isTrailingPaneCollapsing = false
                mountedPaneIDs = paneIDs
                updateRootViews(of: splitView, with: panes)
            } else if !isTrailingPaneCollapsing,
                      paneIDs.count == 1,
                      mountedPaneIDs.count == 2,
                      Array(mountedPaneIDs.dropLast()) == paneIDs {
                // The trailing pane was removed: keep its host drawing its last content until it collapses.
                isTrailingPaneCollapsing = true
                updateRootViews(of: splitView, with: panes)
            } else if !isTrailingPaneCollapsing,
                      mountedPaneIDs.count == 1,
                      paneIDs.count == 2,
                      Array(paneIDs.dropLast()) == mountedPaneIDs,
                      let trailingPane = panes.last {
                // The trailing pane was added: it expands from zero width.
                updateRootViews(of: splitView, with: panes.dropLast())
                let host = addPaneHost(trailingPane, to: splitView)
                // Give the added pane a zero-width frame at the trailing edge. Positioning the
                // divider next to a pane that never had a frame collapses both panes to zero.
                let bounds = splitView.bounds
                let previousPane = splitView.arrangedSubviews[splitView.arrangedSubviews.count - 2]
                previousPane.frame.size.width = max(bounds.width - splitView.dividerThickness, 0)
                host.frame = NSRect(x: bounds.width, y: 0, width: 0, height: bounds.height)
                splitView.adjustSubviews()
                if preservedTrailingPaneWidth == nil {
                    preservedTrailingPaneWidth = clampedTrailingPaneWidth(
                        configuredTrailingPaneWidth(splitView: splitView) ?? idealWidth(of: host)
                    )
                }
                mountedPaneIDs = paneIDs
            } else {
                rebuildPanes(in: splitView, paneIDs: paneIDs, panes: panes)
            }

            if isTrailingPaneCollapsing, trailingPanePresentation <= 0 {
                splitView.arrangedSubviews.last?.removeFromSuperview()
                mountedPaneIDs.removeLast()
                isTrailingPaneCollapsing = false
            }
        }

        @MainActor
        private func updateRootViews(of splitView: NSSplitView, with panes: some Collection<AnyView>) {
            for (host, pane) in zip(splitView.arrangedSubviews, panes) {
                if let host = host as? NSHostingView<AnyView> {
                    host.rootView = pane
                }
            }
        }

        @MainActor
        @discardableResult
        private func addPaneHost(_ pane: AnyView, to splitView: NSSplitView) -> NSHostingView<AnyView> {
            let index = splitView.arrangedSubviews.count
            let host = NSHostingView(rootView: pane)
            // Pane widths are owned by the split view and its minimum and maximum widths;
            // the content's ideal size must not push a pane past them.
            host.sizingOptions = []
            host.translatesAutoresizingMaskIntoConstraints = false
            splitView.addArrangedSubview(host)

            if index == 0 {
                splitView.setHoldingPriority(.defaultLow, forSubviewAt: index)
            } else {
                splitView.setHoldingPriority(.defaultHigh, forSubviewAt: index)
            }
            return host
        }

        @MainActor
        private func rebuildPanes(in splitView: NSSplitView, paneIDs: [AnyHashable], panes: [AnyView]) {
            let oldWidths = splitView.arrangedSubviews.map(\.frame.width)
            let totalOldWidth = oldWidths.reduce(0, +)

            for view in splitView.arrangedSubviews.reversed() {
                view.removeFromSuperview()
            }

            for pane in panes {
                addPaneHost(pane, to: splitView)
            }

            if totalOldWidth > 0, oldWidths.count == panes.count {
                for (index, width) in oldWidths.enumerated() where index < splitView.arrangedSubviews.count {
                    let view = splitView.arrangedSubviews[index]
                    var frame = view.frame
                    frame.size.width = width
                    view.frame = frame
                }
                splitView.adjustSubviews()
            }

            mountedPaneIDs = paneIDs
            isTrailingPaneCollapsing = false
            preservedTrailingPaneWidth = nil
        }

        @MainActor
        func applyPaneWidthConstraints(to splitView: NSSplitView) {
            guard !isApplyingPaneWidthConstraints,
                  splitView.arrangedSubviews.count > 1,
                  splitView.bounds.width > 0 else {
                return
            }

            let totalWidth = splitView.bounds.width
            let dividerThickness = splitView.dividerThickness
            let paneWidth = totalWidth - dividerThickness
            let currentPosition = splitView.arrangedSubviews[0].frame.width

            let keptTrailingPaneWidth = preservedTrailingPaneWidth ?? clampedTrailingPaneWidth(
                configuredTrailingPaneWidth(splitView: splitView)
                    ?? idealWidth(of: splitView.arrangedSubviews[1])
            )
            preservedTrailingPaneWidth = keptTrailingPaneWidth

            let shownPosition = constrainedDividerPosition(
                paneWidth - keptTrailingPaneWidth,
                totalWidth: totalWidth,
                dividerThickness: dividerThickness
            )
            let unalignedPosition: CGFloat
            if trailingPanePresentation < 1 {
                let shownTrailingPaneWidth = paneWidth - shownPosition
                unalignedPosition = min(
                    max(paneWidth - shownTrailingPaneWidth * trailingPanePresentation, 0),
                    paneWidth
                )
            } else {
                unalignedPosition = shownPosition
            }

            // NSSplitView places dividers on device pixels. Aligning the target the same way
            // lets an exact comparison stop the layout loop without leaving a half-pixel error.
            let backingScale = splitView.window?.backingScaleFactor ?? 1
            let targetPosition = (unalignedPosition * backingScale).rounded() / backingScale

            guard targetPosition.isFinite,
                  abs(currentPosition - targetPosition) > 0.001 else {
                return
            }

            isApplyingPaneWidthConstraints = true
            splitView.setPosition(targetPosition, ofDividerAt: 0)
            isApplyingPaneWidthConstraints = false
        }

        @MainActor
        private func configuredTrailingPaneWidth(splitView: NSSplitView) -> CGFloat? {
            if let trailingPaneWidth = configuration.initialTrailingPaneWidth,
               trailingPaneWidth.isFinite {
                return trailingPaneWidth
            }

            if let leadingPaneWidth = configuration.initialLeadingPaneWidth,
               leadingPaneWidth.isFinite {
                return splitView.bounds.width - splitView.dividerThickness - leadingPaneWidth
            }

            return nil
        }

        @MainActor
        private func idealWidth(of pane: NSView) -> CGFloat {
            guard let host = pane as? NSHostingView<AnyView> else {
                return pane.frame.width
            }
            // Panes run with empty sizing options; enable the intrinsic size only to read
            // the content's ideal width.
            host.sizingOptions = .intrinsicContentSize
            let width = host.intrinsicContentSize.width
            host.sizingOptions = []
            return width
        }

        private func clampedTrailingPaneWidth(_ width: CGFloat) -> CGFloat {
            let finiteWidth = width.isFinite ? width : configuration.minimumTrailingPaneWidth
            return min(
                max(finiteWidth, configuration.minimumTrailingPaneWidth),
                configuration.maximumTrailingPaneWidth
            )
        }

        private func constrainedDividerPosition(
            _ proposedPosition: CGFloat,
            totalWidth: CGFloat,
            dividerThickness: CGFloat
        ) -> CGFloat {
            let paneWidth = totalWidth - dividerThickness
            let minimumPosition = max(
                0,
                configuration.minimumLeadingPaneWidth,
                paneWidth - configuration.maximumTrailingPaneWidth
            )
            let maximumPosition = min(
                paneWidth,
                configuration.maximumLeadingPaneWidth,
                paneWidth - configuration.minimumTrailingPaneWidth
            )

            guard minimumPosition <= maximumPosition else {
                let trailingPaneWidth = clampedTrailingPaneWidth(paneWidth - proposedPosition)
                return min(max(paneWidth - trailingPaneWidth, 0), paneWidth)
            }

            return min(max(proposedPosition, minimumPosition), maximumPosition)
        }

        private var isTrailingPaneShown: Bool {
            trailingPanePresentation >= 1 && !isTrailingPaneCollapsing
        }

        func splitViewDidResizeSubviews(_ notification: Notification) {
            // AppKit sets NSSplitViewUserResizeKey to 1 only when the user drags a divider.
            guard isTrailingPaneShown,
                  let splitView = notification.object as? NSSplitView,
                  splitView.arrangedSubviews.count > 1,
                  let userResize = notification.userInfo?["NSSplitViewUserResizeKey"] as? NSNumber,
                  userResize.boolValue else {
                return
            }

            preservedTrailingPaneWidth = clampedTrailingPaneWidth(splitView.arrangedSubviews[1].frame.width)
        }

        func splitView(
            _ splitView: NSSplitView,
            constrainMinCoordinate proposedMinimumPosition: CGFloat,
            ofSubviewAt dividerIndex: Int
        ) -> CGFloat {
            // Pane limits apply to the shown trailing pane only; expansion and collapse run from zero.
            guard isTrailingPaneShown else {
                return proposedMinimumPosition
            }

            return max(
                proposedMinimumPosition,
                configuration.minimumLeadingPaneWidth,
                splitView.bounds.width - splitView.dividerThickness - configuration.maximumTrailingPaneWidth
            )
        }

        func splitView(
            _ splitView: NSSplitView,
            constrainMaxCoordinate proposedMaximumPosition: CGFloat,
            ofSubviewAt dividerIndex: Int
        ) -> CGFloat {
            guard isTrailingPaneShown else {
                return proposedMaximumPosition
            }

            return min(
                proposedMaximumPosition,
                configuration.maximumLeadingPaneWidth,
                splitView.bounds.width - splitView.dividerThickness - configuration.minimumTrailingPaneWidth
            )
        }

        func splitView(_ splitView: NSSplitView, shouldAdjustSizeOfSubview view: NSView) -> Bool {
            // Container resizes go to the leading pane so the trailing pane keeps its width.
            splitView.arrangedSubviews.count < 2 || view !== splitView.arrangedSubviews.last
        }

        func splitView(_ splitView: NSSplitView, canCollapseSubview subview: NSView) -> Bool {
            false
        }

        func splitView(
            _ splitView: NSSplitView,
            additionalEffectiveRectOfDividerAt dividerIndex: Int
        ) -> NSRect {
            guard splitView.arrangedSubviews.count > dividerIndex + 1 else {
                return .zero
            }

            let trailingPane = splitView.arrangedSubviews[dividerIndex + 1]
            let paneFrame = trailingPane.frame
            return NSRect(
                x: paneFrame.origin.x,
                y: paneFrame.origin.y,
                width: configuration.dividerDragStripWidth,
                height: paneFrame.height
            )
        }
    }
}

private final class HSplitPaneSplitView: NSSplitView {
    var layoutHandler: (@MainActor (NSSplitView) -> Void)?

    override func layout() {
        super.layout()
        layoutHandler?(self)
    }
}

private func hSplitPanePreviewPanel(
    title: String,
    target: String,
    systemImage: String,
    color: Color
) -> some View {
    GeometryReader { proxy in
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                    .foregroundStyle(color)
                Text(title)
                    .font(.headline)
                Spacer()
            }

            Text(target)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Text("\(Int(proxy.size.width.rounded())) px")
                .font(.system(.title2, design: .monospaced).weight(.semibold))

            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(color.opacity(0.12))
    }
}

#Preview("H Split Pane Trailing Initial Width") {
    HSplitPane {
        hSplitPanePreviewPanel(
            title: "Content",
            target: "Flexible leading pane",
            systemImage: "rectangle.3.group",
            color: .blue
        )

        hSplitPanePreviewPanel(
            title: "Inspector",
            target: "Initial width 120 px",
            systemImage: "sidebar.trailing",
            color: .green
        )
    }
    .leadingPaneWidth(minimum: 180)
    .trailingPaneWidth(120, minimum: 80, maximum: 220)
    .dividerDragStrip(width: 10)
    .frame(width: 520, height: 280)
}

#Preview("H Split Pane Trailing Maximum Clamp") {
    HSplitPane {
        hSplitPanePreviewPanel(
            title: "Content",
            target: "Trailing request exceeds max",
            systemImage: "rectangle.3.group",
            color: .indigo
        )

        hSplitPanePreviewPanel(
            title: "Inspector",
            target: "Requested 240 px, max 120 px",
            systemImage: "lock.rectangle",
            color: .orange
        )
    }
    .leadingPaneWidth(minimum: 180)
    .trailingPaneWidth(240, minimum: 80, maximum: 120)
    .dividerDragStrip(width: 10)
    .frame(width: 520, height: 280)
}

#Preview("H Split Pane Leading Initial Width") {
    HSplitPane {
        hSplitPanePreviewPanel(
            title: "Navigator",
            target: "Initial width 160 px",
            systemImage: "sidebar.leading",
            color: .purple
        )

        hSplitPanePreviewPanel(
            title: "Detail",
            target: "Flexible trailing pane",
            systemImage: "doc.text",
            color: .teal
        )
    }
    .leadingPaneWidth(160, minimum: 120, maximum: 220)
    .trailingPaneWidth(minimum: 200)
    .dividerDragStrip(width: 10)
    .frame(width: 520, height: 280)
}

#Preview("H Split Pane Leading Zero") {
    HSplitPane {
        Color.clear
            .frame(width: 0)

        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "sidebar.trailing")
                    .font(.system(size: 28))
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Details")
                        .font(.largeTitle.weight(.semibold))
                    Text("Leading pane is zero width")
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            List {
                Section("Selection") {
                    Label("api-gateway", systemImage: "network")
                    Label("Ready", systemImage: "checkmark.circle")
                    Label("Port 18080", systemImage: "number")
                }
            }
            .listStyle(.inset)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .windowBackgroundColor))
    }
    .leadingPaneWidth(0, minimum: 0)
    .trailingPaneWidth(minimum: 220)
    .dividerDragStrip(width: 10)
    .frame(width: 520, height: 360)
}

#Preview("H Split Pane Trailing Zero") {
    HSplitPane {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "rectangle.3.group")
                    .foregroundStyle(.secondary)
                Text("Workspace")
                    .font(.headline)
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(height: 44)

            Divider()

            Form {
                Section("Layout") {
                    LabeledContent("Leading Min", value: "220 px")
                    LabeledContent("Trailing Min", value: "0 px")
                    LabeledContent("Drag Strip", value: "10 px")
                }

                Section("Services") {
                    LabeledContent("Running", value: "4")
                    LabeledContent("Warnings", value: "2")
                }
            }
            .formStyle(.grouped)
            .scrollContentBackground(.hidden)
        }
        .background(Color(nsColor: .controlBackgroundColor))

        Color.clear
            .frame(width: 0)
    }
    .leadingPaneWidth(minimum: 220)
    .trailingPaneWidth(0, minimum: 0)
    .dividerDragStrip(width: 10)
    .frame(width: 520, height: 360)
}
