import MacComponent
import SwiftUI

struct TrailingPaneFixture: View {
    let model: PanePresentationModel
    var minimumLeadingPaneWidth: CGFloat = 100
    var trailingPaneWidth: CGFloat? = 200
    var trailingContentWidth: CGFloat?

    var body: some View {
        if let trailingPaneWidth {
            panes
                .trailingPaneWidth(trailingPaneWidth, minimum: 120, maximum: 300)
        } else {
            panes
                .trailingPaneWidth(minimum: 120, maximum: 300)
        }
    }

    private var panes: some View {
        HSplitPane {
            Color.red
            if model.showsTrailingPane {
                if let trailingContentWidth {
                    Text("Trailing pane content")
                        .frame(width: trailingContentWidth)
                } else {
                    Text("Trailing pane content")
                        .frame(idealWidth: 260)
                }
            }
        }
        .leadingPaneWidth(minimum: minimumLeadingPaneWidth)
    }
}
