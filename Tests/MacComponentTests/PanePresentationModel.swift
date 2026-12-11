import Observation

@MainActor
@Observable
final class PanePresentationModel {
    var showsTrailingPane: Bool
    var showsBottomPane: Bool

    init(showsTrailingPane: Bool = true, showsBottomPane: Bool = true) {
        self.showsTrailingPane = showsTrailingPane
        self.showsBottomPane = showsBottomPane
    }
}
