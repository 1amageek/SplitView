import AppKit
import SwiftUI

public struct VSplitPane<Content: View>: View {
    @Environment(\.vSplitPaneInitialTopPaneHeight) private var initialTopPaneHeight
    @Environment(\.vSplitPaneInitialBottomPaneHeight) private var initialBottomPaneHeight
    @Environment(\.vSplitPaneMinimumTopPaneHeight) private var minimumTopPaneHeight
    @Environment(\.vSplitPaneMinimumBottomPaneHeight) private var minimumBottomPaneHeight
    @Environment(\.vSplitPaneMaximumTopPaneHeight) private var maximumTopPaneHeight
    @Environment(\.vSplitPaneMaximumBottomPaneHeight) private var maximumBottomPaneHeight
    @Environment(\.vSplitPaneDividerDragStripHeight) private var dividerDragStripHeight

    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        Group(subviews: content) { subviews in
            VSplitPaneTransition(
                bottomPanePresentation: subviews.count > 1 ? 1 : 0,
                configuration: VSplitPaneConfiguration(
                    initialTopPaneHeight: initialTopPaneHeight,
                    initialBottomPaneHeight: initialBottomPaneHeight,
                    minimumTopPaneHeight: minimumTopPaneHeight,
                    minimumBottomPaneHeight: minimumBottomPaneHeight,
                    maximumTopPaneHeight: maximumTopPaneHeight,
                    maximumBottomPaneHeight: maximumBottomPaneHeight,
                    dividerDragStripHeight: dividerDragStripHeight
                ),
                paneIDs: subviews.map { AnyHashable($0.id) },
                panes: subviews.map { AnyView($0) }
            )
        }
    }
}

/// Interpolates the bottom pane presentation so that showing or hiding the bottom
/// pane follows the current transaction's animation frame by frame.
private struct VSplitPaneTransition: View, Animatable {
    var bottomPanePresentation: Double
    let configuration: VSplitPaneConfiguration
    let paneIDs: [AnyHashable]
    let panes: [AnyView]

    nonisolated var animatableData: Double {
        get { bottomPanePresentation }
        set { bottomPanePresentation = newValue }
    }

    var body: some View {
        VSplitPaneRepresentable(
            configuration: configuration,
            paneIDs: paneIDs,
            panes: panes,
            bottomPanePresentation: min(max(bottomPanePresentation, 0), 1)
        )
    }
}

public extension View {
    func topPaneHeight(_ height: CGFloat) -> some View {
        environment(\.vSplitPaneInitialTopPaneHeight, height)
    }

    func topPaneHeight(_ height: CGFloat, minimum minimumHeight: CGFloat) -> some View {
        topPaneHeight(height)
            .topPaneHeight(minimum: minimumHeight)
    }

    func topPaneHeight(_ height: CGFloat, maximum maximumHeight: CGFloat) -> some View {
        topPaneHeight(height)
            .topPaneHeight(maximum: maximumHeight)
    }

    func topPaneHeight(_ height: CGFloat, minimum minimumHeight: CGFloat, maximum maximumHeight: CGFloat) -> some View {
        topPaneHeight(height)
            .topPaneHeight(minimum: minimumHeight)
            .topPaneHeight(maximum: maximumHeight)
    }

    func bottomPaneHeight(_ height: CGFloat) -> some View {
        environment(\.vSplitPaneInitialBottomPaneHeight, height)
    }

    func bottomPaneHeight(_ height: CGFloat, minimum minimumHeight: CGFloat) -> some View {
        bottomPaneHeight(height)
            .bottomPaneHeight(minimum: minimumHeight)
    }

    func bottomPaneHeight(_ height: CGFloat, maximum maximumHeight: CGFloat) -> some View {
        bottomPaneHeight(height)
            .bottomPaneHeight(maximum: maximumHeight)
    }

    func bottomPaneHeight(_ height: CGFloat, minimum minimumHeight: CGFloat, maximum maximumHeight: CGFloat) -> some View {
        bottomPaneHeight(height)
            .bottomPaneHeight(minimum: minimumHeight)
            .bottomPaneHeight(maximum: maximumHeight)
    }

    func topPaneHeight(minimum height: CGFloat) -> some View {
        environment(\.vSplitPaneMinimumTopPaneHeight, height)
    }

    func topPaneHeight(minimum minimumHeight: CGFloat, maximum maximumHeight: CGFloat) -> some View {
        topPaneHeight(minimum: minimumHeight)
            .topPaneHeight(maximum: maximumHeight)
    }

    func bottomPaneHeight(minimum height: CGFloat) -> some View {
        environment(\.vSplitPaneMinimumBottomPaneHeight, height)
    }

    func bottomPaneHeight(minimum minimumHeight: CGFloat, maximum maximumHeight: CGFloat) -> some View {
        bottomPaneHeight(minimum: minimumHeight)
            .bottomPaneHeight(maximum: maximumHeight)
    }

    func topPaneHeight(maximum height: CGFloat) -> some View {
        environment(\.vSplitPaneMaximumTopPaneHeight, height)
    }

    func bottomPaneHeight(maximum height: CGFloat) -> some View {
        environment(\.vSplitPaneMaximumBottomPaneHeight, height)
    }

    func dividerDragStrip(height: CGFloat) -> some View {
        environment(\.vSplitPaneDividerDragStripHeight, height)
    }
}

private struct VSplitPaneConfiguration: Sendable {
    var initialTopPaneHeight: CGFloat?
    var initialBottomPaneHeight: CGFloat?
    var minimumTopPaneHeight: CGFloat
    var minimumBottomPaneHeight: CGFloat
    var maximumTopPaneHeight: CGFloat
    var maximumBottomPaneHeight: CGFloat
    var dividerDragStripHeight: CGFloat

    init(
        initialTopPaneHeight: CGFloat? = nil,
        initialBottomPaneHeight: CGFloat? = nil,
        minimumTopPaneHeight: CGFloat = 200,
        minimumBottomPaneHeight: CGFloat = 80,
        maximumTopPaneHeight: CGFloat = .infinity,
        maximumBottomPaneHeight: CGFloat = .infinity,
        dividerDragStripHeight: CGFloat = 8
    ) {
        self.initialTopPaneHeight = initialTopPaneHeight
        self.initialBottomPaneHeight = initialBottomPaneHeight
        self.minimumTopPaneHeight = minimumTopPaneHeight
        self.minimumBottomPaneHeight = minimumBottomPaneHeight
        self.maximumTopPaneHeight = max(maximumTopPaneHeight, minimumTopPaneHeight)
        self.maximumBottomPaneHeight = max(maximumBottomPaneHeight, minimumBottomPaneHeight)
        self.dividerDragStripHeight = dividerDragStripHeight
    }
}

private struct VSplitPaneInitialTopPaneHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

private struct VSplitPaneInitialBottomPaneHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

private struct VSplitPaneMinimumTopPaneHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 200
}

private struct VSplitPaneMinimumBottomPaneHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 80
}

private struct VSplitPaneMaximumTopPaneHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = .infinity
}

private struct VSplitPaneMaximumBottomPaneHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = .infinity
}

private struct VSplitPaneDividerDragStripHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 8
}

private extension EnvironmentValues {
    var vSplitPaneInitialTopPaneHeight: CGFloat? {
        get { self[VSplitPaneInitialTopPaneHeightKey.self] }
        set { self[VSplitPaneInitialTopPaneHeightKey.self] = newValue }
    }

    var vSplitPaneInitialBottomPaneHeight: CGFloat? {
        get { self[VSplitPaneInitialBottomPaneHeightKey.self] }
        set { self[VSplitPaneInitialBottomPaneHeightKey.self] = newValue }
    }

    var vSplitPaneMinimumTopPaneHeight: CGFloat {
        get { self[VSplitPaneMinimumTopPaneHeightKey.self] }
        set { self[VSplitPaneMinimumTopPaneHeightKey.self] = newValue }
    }

    var vSplitPaneMinimumBottomPaneHeight: CGFloat {
        get { self[VSplitPaneMinimumBottomPaneHeightKey.self] }
        set { self[VSplitPaneMinimumBottomPaneHeightKey.self] = newValue }
    }

    var vSplitPaneMaximumTopPaneHeight: CGFloat {
        get { self[VSplitPaneMaximumTopPaneHeightKey.self] }
        set { self[VSplitPaneMaximumTopPaneHeightKey.self] = newValue }
    }

    var vSplitPaneMaximumBottomPaneHeight: CGFloat {
        get { self[VSplitPaneMaximumBottomPaneHeightKey.self] }
        set { self[VSplitPaneMaximumBottomPaneHeightKey.self] = newValue }
    }

    var vSplitPaneDividerDragStripHeight: CGFloat {
        get { self[VSplitPaneDividerDragStripHeightKey.self] }
        set { self[VSplitPaneDividerDragStripHeightKey.self] = newValue }
    }
}

private struct VSplitPaneRepresentable: NSViewRepresentable {
    let configuration: VSplitPaneConfiguration
    let paneIDs: [AnyHashable]
    let panes: [AnyView]
    let bottomPanePresentation: Double

    func makeNSView(context: Context) -> NSSplitView {
        let splitView = VSplitPaneSplitView()
        splitView.isVertical = false
        splitView.dividerStyle = .thin
        splitView.delegate = context.coordinator
        splitView.layoutHandler = { [weak coordinator = context.coordinator] splitView in
            coordinator?.applyPaneHeightConstraints(to: splitView)
        }
        context.coordinator.configuration = configuration
        context.coordinator.reconcilePanes(
            in: splitView,
            paneIDs: paneIDs,
            panes: panes,
            bottomPanePresentation: bottomPanePresentation
        )
        return splitView
    }

    func updateNSView(_ splitView: NSSplitView, context: Context) {
        context.coordinator.update(configuration: configuration)
        context.coordinator.reconcilePanes(
            in: splitView,
            paneIDs: paneIDs,
            panes: panes,
            bottomPanePresentation: bottomPanePresentation
        )
        context.coordinator.applyPaneHeightConstraints(to: splitView)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(configuration: configuration)
    }

    final class Coordinator: NSObject, NSSplitViewDelegate {
        var configuration: VSplitPaneConfiguration
        private var isApplyingPaneHeightConstraints = false
        // Identities of the mounted panes, in arranged order. While the bottom pane
        // collapses, its identity stays here although its child is gone.
        private var mountedPaneIDs: [AnyHashable] = []
        private var isBottomPaneCollapsing = false
        // 0 while the bottom pane is hidden, 1 while it is shown.
        private var bottomPanePresentation: Double = 1
        // The bottom pane height that survives split view resizes and hide/show cycles.
        // Only the initial layout and user divider drags change it.
        private var preservedBottomPaneHeight: CGFloat?

        init(configuration: VSplitPaneConfiguration) {
            self.configuration = configuration
        }

        func update(configuration: VSplitPaneConfiguration) {
            if self.configuration.initialTopPaneHeight != configuration.initialTopPaneHeight ||
                self.configuration.initialBottomPaneHeight != configuration.initialBottomPaneHeight {
                preservedBottomPaneHeight = nil
            }

            self.configuration = configuration
        }

        @MainActor
        func reconcilePanes(
            in splitView: NSSplitView,
            paneIDs: [AnyHashable],
            panes: [AnyView],
            bottomPanePresentation: Double
        ) {
            self.bottomPanePresentation = bottomPanePresentation
            let visiblePaneIDs = isBottomPaneCollapsing
                ? Array(mountedPaneIDs.dropLast())
                : mountedPaneIDs

            if paneIDs == visiblePaneIDs {
                updateRootViews(of: splitView, with: panes)
            } else if isBottomPaneCollapsing,
                      paneIDs.count == 2,
                      Array(paneIDs.dropLast()) == visiblePaneIDs {
                // The bottom pane comes back while it is still collapsing: reuse its host.
                isBottomPaneCollapsing = false
                mountedPaneIDs = paneIDs
                updateRootViews(of: splitView, with: panes)
            } else if !isBottomPaneCollapsing,
                      paneIDs.count == 1,
                      mountedPaneIDs.count == 2,
                      Array(mountedPaneIDs.dropLast()) == paneIDs {
                // The bottom pane was removed: keep its host drawing its last content until it collapses.
                isBottomPaneCollapsing = true
                updateRootViews(of: splitView, with: panes)
            } else if !isBottomPaneCollapsing,
                      mountedPaneIDs.count == 1,
                      paneIDs.count == 2,
                      Array(paneIDs.dropLast()) == mountedPaneIDs,
                      let bottomPane = panes.last {
                // The bottom pane was added: it expands from zero height.
                updateRootViews(of: splitView, with: panes.dropLast())
                let host = addPaneHost(bottomPane, to: splitView)
                // Give the added pane a zero-height frame at the bottom edge. Positioning the
                // divider next to a pane that never had a frame collapses both panes to zero.
                let bounds = splitView.bounds
                let previousPane = splitView.arrangedSubviews[splitView.arrangedSubviews.count - 2]
                previousPane.frame.size.height = max(bounds.height - splitView.dividerThickness, 0)
                host.frame = NSRect(x: 0, y: bounds.height, width: bounds.width, height: 0)
                splitView.adjustSubviews()
                if preservedBottomPaneHeight == nil {
                    preservedBottomPaneHeight = clampedBottomPaneHeight(
                        configuredBottomPaneHeight(splitView: splitView) ?? idealHeight(of: host)
                    )
                }
                mountedPaneIDs = paneIDs
            } else {
                rebuildPanes(in: splitView, paneIDs: paneIDs, panes: panes)
            }

            if isBottomPaneCollapsing, bottomPanePresentation <= 0 {
                splitView.arrangedSubviews.last?.removeFromSuperview()
                mountedPaneIDs.removeLast()
                isBottomPaneCollapsing = false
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
            // Pane heights are owned by the split view and its minimum and maximum heights;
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
            let oldHeights = splitView.arrangedSubviews.map(\.frame.height)
            let totalOldHeight = oldHeights.reduce(0, +)

            for view in splitView.arrangedSubviews.reversed() {
                view.removeFromSuperview()
            }

            for pane in panes {
                addPaneHost(pane, to: splitView)
            }

            if totalOldHeight > 0, oldHeights.count == panes.count {
                for (index, height) in oldHeights.enumerated() where index < splitView.arrangedSubviews.count {
                    let view = splitView.arrangedSubviews[index]
                    var frame = view.frame
                    frame.size.height = height
                    view.frame = frame
                }
                splitView.adjustSubviews()
            }

            mountedPaneIDs = paneIDs
            isBottomPaneCollapsing = false
            preservedBottomPaneHeight = nil
        }

        @MainActor
        func applyPaneHeightConstraints(to splitView: NSSplitView) {
            guard !isApplyingPaneHeightConstraints,
                  splitView.arrangedSubviews.count > 1,
                  splitView.bounds.height > 0 else {
                return
            }

            let totalHeight = splitView.bounds.height
            let dividerThickness = splitView.dividerThickness
            let paneHeight = totalHeight - dividerThickness
            let currentPosition = splitView.arrangedSubviews[0].frame.height

            let keptBottomPaneHeight = preservedBottomPaneHeight ?? clampedBottomPaneHeight(
                configuredBottomPaneHeight(splitView: splitView)
                    ?? idealHeight(of: splitView.arrangedSubviews[1])
            )
            preservedBottomPaneHeight = keptBottomPaneHeight

            let shownPosition = constrainedDividerPosition(
                paneHeight - keptBottomPaneHeight,
                totalHeight: totalHeight,
                dividerThickness: dividerThickness
            )
            let unalignedPosition: CGFloat
            if bottomPanePresentation < 1 {
                let shownBottomPaneHeight = paneHeight - shownPosition
                unalignedPosition = min(
                    max(paneHeight - shownBottomPaneHeight * bottomPanePresentation, 0),
                    paneHeight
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

            isApplyingPaneHeightConstraints = true
            splitView.setPosition(targetPosition, ofDividerAt: 0)
            isApplyingPaneHeightConstraints = false
        }

        @MainActor
        private func configuredBottomPaneHeight(splitView: NSSplitView) -> CGFloat? {
            if let bottomPaneHeight = configuration.initialBottomPaneHeight,
               bottomPaneHeight.isFinite {
                return bottomPaneHeight
            }

            if let topPaneHeight = configuration.initialTopPaneHeight,
               topPaneHeight.isFinite {
                return splitView.bounds.height - splitView.dividerThickness - topPaneHeight
            }

            return nil
        }

        @MainActor
        private func idealHeight(of pane: NSView) -> CGFloat {
            guard let host = pane as? NSHostingView<AnyView> else {
                return pane.frame.height
            }
            // Panes run with empty sizing options; enable the intrinsic size only to read
            // the content's ideal height.
            host.sizingOptions = .intrinsicContentSize
            let height = host.intrinsicContentSize.height
            host.sizingOptions = []
            return height
        }

        private func clampedBottomPaneHeight(_ height: CGFloat) -> CGFloat {
            let finiteHeight = height.isFinite ? height : configuration.minimumBottomPaneHeight
            return min(
                max(finiteHeight, configuration.minimumBottomPaneHeight),
                configuration.maximumBottomPaneHeight
            )
        }

        private func constrainedDividerPosition(
            _ proposedPosition: CGFloat,
            totalHeight: CGFloat,
            dividerThickness: CGFloat
        ) -> CGFloat {
            let paneHeight = totalHeight - dividerThickness
            let minimumPosition = max(
                0,
                configuration.minimumTopPaneHeight,
                paneHeight - configuration.maximumBottomPaneHeight
            )
            let maximumPosition = min(
                paneHeight,
                configuration.maximumTopPaneHeight,
                paneHeight - configuration.minimumBottomPaneHeight
            )

            guard minimumPosition <= maximumPosition else {
                let bottomPaneHeight = clampedBottomPaneHeight(paneHeight - proposedPosition)
                return min(max(paneHeight - bottomPaneHeight, 0), paneHeight)
            }

            return min(max(proposedPosition, minimumPosition), maximumPosition)
        }

        private var isBottomPaneShown: Bool {
            bottomPanePresentation >= 1 && !isBottomPaneCollapsing
        }

        func splitViewDidResizeSubviews(_ notification: Notification) {
            // AppKit sets NSSplitViewUserResizeKey to 1 only when the user drags a divider.
            guard isBottomPaneShown,
                  let splitView = notification.object as? NSSplitView,
                  splitView.arrangedSubviews.count > 1,
                  let userResize = notification.userInfo?["NSSplitViewUserResizeKey"] as? NSNumber,
                  userResize.boolValue else {
                return
            }

            preservedBottomPaneHeight = clampedBottomPaneHeight(splitView.arrangedSubviews[1].frame.height)
        }

        func splitView(
            _ splitView: NSSplitView,
            constrainMinCoordinate proposedMinimumPosition: CGFloat,
            ofSubviewAt dividerIndex: Int
        ) -> CGFloat {
            // Pane limits apply to the shown bottom pane only; expansion and collapse run from zero.
            guard isBottomPaneShown else {
                return proposedMinimumPosition
            }

            return max(
                proposedMinimumPosition,
                configuration.minimumTopPaneHeight,
                splitView.bounds.height - splitView.dividerThickness - configuration.maximumBottomPaneHeight
            )
        }

        func splitView(
            _ splitView: NSSplitView,
            constrainMaxCoordinate proposedMaximumPosition: CGFloat,
            ofSubviewAt dividerIndex: Int
        ) -> CGFloat {
            guard isBottomPaneShown else {
                return proposedMaximumPosition
            }

            return min(
                proposedMaximumPosition,
                configuration.maximumTopPaneHeight,
                splitView.bounds.height - splitView.dividerThickness - configuration.minimumBottomPaneHeight
            )
        }

        func splitView(_ splitView: NSSplitView, shouldAdjustSizeOfSubview view: NSView) -> Bool {
            // Container resizes go to the top pane so the bottom pane keeps its height.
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

            let bottomPane = splitView.arrangedSubviews[dividerIndex + 1]
            let paneFrame = bottomPane.frame
            return NSRect(
                x: paneFrame.origin.x,
                y: paneFrame.origin.y,
                width: paneFrame.width,
                height: configuration.dividerDragStripHeight
            )
        }
    }
}

private final class VSplitPaneSplitView: NSSplitView {
    var layoutHandler: (@MainActor (NSSplitView) -> Void)?

    override func layout() {
        super.layout()
        layoutHandler?(self)
    }
}

private func vSplitPanePreviewPanel(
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

            Text("\(Int(proxy.size.height.rounded())) px")
                .font(.system(.title2, design: .monospaced).weight(.semibold))

            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(color.opacity(0.12))
    }
}

#Preview("V Split Pane Bottom Initial Height") {
    VSplitPane {
        vSplitPanePreviewPanel(
            title: "Editor",
            target: "Flexible top pane",
            systemImage: "square.and.pencil",
            color: .blue
        )

        vSplitPanePreviewPanel(
            title: "Console",
            target: "Initial height 120 px",
            systemImage: "terminal",
            color: .green
        )
    }
    .topPaneHeight(minimum: 180)
    .bottomPaneHeight(120, minimum: 80, maximum: 180)
    .dividerDragStrip(height: 10)
    .frame(width: 560, height: 420)
}

#Preview("V Split Pane Bottom Maximum Clamp") {
    VSplitPane {
        vSplitPanePreviewPanel(
            title: "Editor",
            target: "Bottom request exceeds max",
            systemImage: "square.and.pencil",
            color: .indigo
        )

        vSplitPanePreviewPanel(
            title: "Console",
            target: "Requested 220 px, max 120 px",
            systemImage: "lock.rectangle",
            color: .orange
        )
    }
    .topPaneHeight(minimum: 180)
    .bottomPaneHeight(220, minimum: 80, maximum: 120)
    .dividerDragStrip(height: 10)
    .frame(width: 560, height: 420)
}

#Preview("V Split Pane Top Initial Height") {
    VSplitPane {
        vSplitPanePreviewPanel(
            title: "Timeline",
            target: "Initial height 220 px",
            systemImage: "list.bullet.rectangle",
            color: .purple
        )

        vSplitPanePreviewPanel(
            title: "Output",
            target: "Flexible bottom pane",
            systemImage: "text.alignleft",
            color: .teal
        )
    }
    .topPaneHeight(220, minimum: 160, maximum: 280)
    .bottomPaneHeight(minimum: 100)
    .dividerDragStrip(height: 10)
    .frame(width: 560, height: 420)
}

#Preview("V Split Pane Top Zero") {
    VSplitPane {
        Color.clear
            .frame(height: 0)

        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "terminal")
                    .font(.system(size: 28))
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Output")
                        .font(.largeTitle.weight(.semibold))
                    Text("Top pane is zero height")
                        .foregroundStyle(.secondary)
                }

                Spacer()
            }

            List {
                Section("Log Lines") {
                    Label("build started", systemImage: "play")
                    Label("resolving package graph", systemImage: "shippingbox")
                    Label("build complete", systemImage: "checkmark.circle")
                }
            }
            .listStyle(.inset)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .windowBackgroundColor))
    }
    .topPaneHeight(0, minimum: 0)
    .bottomPaneHeight(minimum: 160)
    .dividerDragStrip(height: 10)
    .frame(width: 620, height: 420)
}

#Preview("V Split Pane Bottom Zero") {
    VSplitPane {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "square.and.pencil")
                    .foregroundStyle(.secondary)
                Text("Editor")
                    .font(.headline)
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(height: 40)

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Canvas")
                    Text("Properties")
                    Text("History")
                }
                .font(.body)
                .textSelection(.enabled)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(Color(nsColor: .textBackgroundColor))

        Color.clear
            .frame(height: 0)
    }
    .topPaneHeight(minimum: 160)
    .bottomPaneHeight(0, minimum: 0)
    .dividerDragStrip(height: 10)
    .frame(width: 620, height: 420)
}
