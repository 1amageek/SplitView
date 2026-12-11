import AppKit
import SwiftUI
import Testing
@testable import MacComponent

extension SplitPaneTests {
    /// Verifies the VSplitPane contracts in SPEC.md against a real NSSplitView in an on-screen window.
    @MainActor
    @Suite
    struct VSplitPaneTests {
        @Test("A1: the bottom pane keeps its height while the container resizes")
        func bottomPaneKeepsHeightWhenContainerResizes() throws {
            let model = PanePresentationModel()
            let harness = SplitPaneHarness(width: 400, height: 800, content: BottomPaneFixture(model: model))
            defer { harness.close() }
            harness.settle()
            #expect(harness.paneLengths == [599, 200])

            harness.resize(height: 600)
            #expect(harness.paneLengths == [399, 200])

            harness.resize(height: 1000)
            #expect(harness.paneLengths == [799, 200])
        }

        @Test("A1, A2: a clamped bottom pane meets the top minimum exactly and restores its height")
        func clampedBottomPaneRestoresKeptHeight() throws {
            let model = PanePresentationModel()
            let harness = SplitPaneHarness(
                width: 400,
                height: 800,
                content: BottomPaneFixture(model: model, minimumTopPaneHeight: 250)
            )
            defer { harness.close() }
            harness.settle()

            harness.resize(height: 400)
            let splitView = try #require(harness.splitView)
            #expect(harness.paneLengths == [250, 149])
            #expect(harness.paneLengths.reduce(0, +) + splitView.dividerThickness == 400)

            harness.resize(height: 800)
            #expect(harness.paneLengths == [599, 200])
        }

        @Test("A3: hiding and showing without animation keeps the top host and the kept height")
        func hidingAndShowingWithoutAnimationKeepsTopHost() throws {
            let model = PanePresentationModel()
            let harness = SplitPaneHarness(width: 400, height: 800, content: BottomPaneFixture(model: model))
            defer { harness.close() }
            harness.settle()
            let splitView = try #require(harness.splitView)
            let topHost = try #require(splitView.arrangedSubviews.first)

            model.showsBottomPane = false
            harness.settle()
            #expect(harness.paneLengths == [800])
            #expect(splitView.arrangedSubviews.first === topHost)

            harness.resize(height: 700)
            #expect(harness.paneLengths == [700])

            model.showsBottomPane = true
            harness.settle()
            #expect(harness.paneLengths == [499, 200])
            #expect(splitView.arrangedSubviews.first === topHost)
        }

        @Test("A4: animated hide and show pass through intermediate heights and end exactly")
        func animatedPresentationPassesIntermediateHeights() throws {
            let model = PanePresentationModel()
            let harness = SplitPaneHarness(width: 400, height: 800, content: BottomPaneFixture(model: model))
            defer { harness.close() }
            harness.settle()

            withAnimation(.linear(duration: 0.3)) {
                model.showsBottomPane = false
            }
            let hidingHeights = sampleBottomHeights(harness)
            #expect(hidingHeights.contains { $0 > 20 && $0 < 180 })
            #expect(harness.paneLengths == [800])

            withAnimation(.linear(duration: 0.3)) {
                model.showsBottomPane = true
            }
            let showingHeights = sampleBottomHeights(harness)
            #expect(showingHeights.contains { $0 > 20 && $0 < 180 })
            #expect(harness.paneLengths == [599, 200])
        }

        @Test("A5: a divider drag changes the kept height that survives resizes and hide/show")
        func dividerDragChangesKeptHeight() throws {
            let model = PanePresentationModel()
            let harness = SplitPaneHarness(width: 400, height: 800, content: BottomPaneFixture(model: model))
            defer { harness.close() }
            harness.settle()

            // Window coordinates grow upward, so dragging up by 60 points grows the bottom pane.
            harness.dragDivider(by: 60)
            #expect(harness.paneLengths == [539, 260])

            harness.resize(height: 700)
            #expect(harness.paneLengths == [439, 260])

            model.showsBottomPane = false
            harness.settle()
            model.showsBottomPane = true
            harness.settle()
            #expect(harness.paneLengths == [439, 260])
        }

        @Test("H5: without an initial height, an added bottom pane opens at its content's ideal height")
        func addedBottomPaneOpensAtIdealHeight() throws {
            let model = PanePresentationModel(showsBottomPane: false)
            let harness = SplitPaneHarness(
                width: 400,
                height: 800,
                content: BottomPaneFixture(model: model, bottomPaneHeight: nil)
            )
            defer { harness.close() }
            harness.settle()
            #expect(harness.paneLengths == [800])

            model.showsBottomPane = true
            harness.settle()
            #expect(harness.paneLengths == [539, 260])
        }

        @Test("H6: a fixed content height does not push the bottom pane past its maximum")
        func contentHeightDoesNotPushPanePastMaximum() throws {
            let model = PanePresentationModel()
            let harness = SplitPaneHarness(
                width: 400,
                height: 800,
                content: BottomPaneFixture(model: model, bottomContentHeight: 500)
            )
            defer { harness.close() }
            harness.settle()
            #expect(harness.paneLengths == [599, 200])

            harness.resize(height: 900)
            #expect(harness.paneLengths == [699, 200])
        }

        // Samples for well past the 0.3 s animation so the final state has settled when it returns.
        private func sampleBottomHeights(_ harness: SplitPaneHarness) -> [CGFloat] {
            var heights: [CGFloat] = []
            let deadline = ContinuousClock.now + .milliseconds(1200)
            while ContinuousClock.now < deadline {
                harness.settle(for: .milliseconds(16))
                let paneLengths = harness.paneLengths
                if paneLengths.count > 1 {
                    heights.append(paneLengths[1])
                }
            }
            return heights
        }
    }
}
