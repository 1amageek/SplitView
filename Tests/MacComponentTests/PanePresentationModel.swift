import Observation

@MainActor
@Observable
final class PanePresentationModel {
    var showsTrailingPane: Bool

    init(showsTrailingPane: Bool) {
        self.showsTrailingPane = showsTrailingPane
    }
}
