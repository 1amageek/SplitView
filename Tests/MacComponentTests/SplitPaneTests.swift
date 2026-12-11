import Testing

/// Groups every split pane suite under one serialized parent: the suites share on-screen
/// windows, the main run loop, and the application event queue used for synthesized drags.
@Suite(.serialized)
enum SplitPaneTests {}
