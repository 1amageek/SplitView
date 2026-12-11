import MacComponent
import SwiftUI

struct BottomPaneFixture: View {
    let model: PanePresentationModel
    var minimumTopPaneHeight: CGFloat = 100
    var bottomPaneHeight: CGFloat? = 200
    var bottomContentHeight: CGFloat?

    var body: some View {
        if let bottomPaneHeight {
            panes
                .bottomPaneHeight(bottomPaneHeight, minimum: 120, maximum: 300)
        } else {
            panes
                .bottomPaneHeight(minimum: 120, maximum: 300)
        }
    }

    private var panes: some View {
        VSplitPane {
            Color.red
            if model.showsBottomPane {
                if let bottomContentHeight {
                    Text("Bottom pane content")
                        .frame(height: bottomContentHeight)
                } else {
                    Text("Bottom pane content")
                        .frame(idealHeight: 260)
                }
            }
        }
        .topPaneHeight(minimum: minimumTopPaneHeight)
    }
}
