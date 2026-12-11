import AppKit
import SwiftUI
import Testing
@testable import MacComponent

extension SplitPaneTests {
    /// Verifies the HSplitPane contracts in SPEC.md against a real NSSplitView in an on-screen window.
    @MainActor
    @Suite
    struct HSplitPaneTests {
        @Test("A1: the trailing pane keeps its width while the container resizes")
        func trailingPaneKeepsWidthWhenContainerResizes() throws {
            let model = PanePresentationModel(showsTrailingPane: true)
            let harness = SplitPaneHarness(width: 800, content: TrailingPaneFixture(model: model))
            defer { harness.close() }
            harness.settle()
            #expect(harness.paneLengths == [599, 200])

            harness.resize(width: 600)
            #expect(harness.paneLengths == [399, 200])

            harness.resize(width: 1000)
            #expect(harness.paneLengths == [799, 200])
        }

        @Test("A1, A2: a clamped trailing pane meets the leading minimum exactly and restores its width")
        func clampedTrailingPaneRestoresKeptWidth() throws {
            let model = PanePresentationModel(showsTrailingPane: true)
            let harness = SplitPaneHarness(
                width: 800,
                content: TrailingPaneFixture(model: model, minimumLeadingPaneWidth: 250)
            )
            defer { harness.close() }
            harness.settle()

            harness.resize(width: 400)
            let splitView = try #require(harness.splitView)
            #expect(harness.paneLengths == [250, 149])
            #expect(harness.paneLengths.reduce(0, +) + splitView.dividerThickness == 400)

            harness.resize(width: 800)
            #expect(harness.paneLengths == [599, 200])
        }

        @Test("A3: hiding and showing without animation keeps the leading host and the kept width")
        func hidingAndShowingWithoutAnimationKeepsLeadingHost() throws {
            let model = PanePresentationModel(showsTrailingPane: true)
            let harness = SplitPaneHarness(width: 800, content: TrailingPaneFixture(model: model))
            defer { harness.close() }
            harness.settle()
            let splitView = try #require(harness.splitView)
            let leadingHost = try #require(splitView.arrangedSubviews.first)

            model.showsTrailingPane = false
            harness.settle()
            #expect(harness.paneLengths == [800])
            #expect(splitView.arrangedSubviews.first === leadingHost)

            harness.resize(width: 700)
            #expect(harness.paneLengths == [700])

            model.showsTrailingPane = true
            harness.settle()
            #expect(harness.paneLengths == [499, 200])
            #expect(splitView.arrangedSubviews.first === leadingHost)
        }

        @Test("A4: animated hide and show pass through intermediate widths and end exactly")
        func animatedPresentationPassesIntermediateWidths() throws {
            let model = PanePresentationModel(showsTrailingPane: true)
            let harness = SplitPaneHarness(width: 800, content: TrailingPaneFixture(model: model))
            defer { harness.close() }
            harness.settle()

            withAnimation(.linear(duration: 0.3)) {
                model.showsTrailingPane = false
            }
            let hidingWidths = sampleTrailingWidths(harness)
            #expect(hidingWidths.contains { $0 > 20 && $0 < 180 })
            #expect(harness.paneLengths == [800])

            withAnimation(.linear(duration: 0.3)) {
                model.showsTrailingPane = true
            }
            let showingWidths = sampleTrailingWidths(harness)
            #expect(showingWidths.contains { $0 > 20 && $0 < 180 })
            #expect(harness.paneLengths == [599, 200])
        }

        @Test("A5: a divider drag changes the kept width that survives resizes and hide/show")
        func dividerDragChangesKeptWidth() throws {
            let model = PanePresentationModel(showsTrailingPane: true)
            let harness = SplitPaneHarness(width: 800, content: TrailingPaneFixture(model: model))
            defer { harness.close() }
            harness.settle()

            harness.dragDivider(by: -60)
            #expect(harness.paneLengths == [539, 260])

            harness.resize(width: 700)
            #expect(harness.paneLengths == [439, 260])

            model.showsTrailingPane = false
            harness.settle()
            model.showsTrailingPane = true
            harness.settle()
            #expect(harness.paneLengths == [439, 260])
        }

        @Test("H5: without an initial width, an added trailing pane opens at its content's ideal width")
        func addedTrailingPaneOpensAtIdealWidth() throws {
            let model = PanePresentationModel(showsTrailingPane: false)
            let harness = SplitPaneHarness(
                width: 800,
                content: TrailingPaneFixture(model: model, trailingPaneWidth: nil)
            )
            defer { harness.close() }
            harness.settle()
            #expect(harness.paneLengths == [800])

            model.showsTrailingPane = true
            harness.settle()
            #expect(harness.paneLengths == [539, 260])
        }

        // Samples for well past the 0.3 s animation so the final state has settled when it returns.
        @Test("H6: a fixed content width does not push the trailing pane past its maximum")
        func contentWidthDoesNotPushPanePastMaximum() throws {
            let model = PanePresentationModel(showsTrailingPane: true)
            let harness = SplitPaneHarness(
                width: 800,
                content: TrailingPaneFixture(model: model, trailingContentWidth: 500)
            )
            defer { harness.close() }
            harness.settle()
            #expect(harness.paneLengths == [599, 200])

            harness.resize(width: 900)
            #expect(harness.paneLengths == [699, 200])
        }

        private func sampleTrailingWidths(_ harness: SplitPaneHarness) -> [CGFloat] {
            var widths: [CGFloat] = []
            let deadline = ContinuousClock.now + .milliseconds(1200)
            while ContinuousClock.now < deadline {
                harness.settle(for: .milliseconds(16))
                let paneLengths = harness.paneLengths
                if paneLengths.count > 1 {
                    widths.append(paneLengths[1])
                }
            }
            return widths
        }
    }
}
