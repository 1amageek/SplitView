# mac-component SPEC

## HSplitPane

`HSplitPane` lays out a leading pane and an optional trailing pane side by side, backed by `NSSplitView`.

### Pane sizing contract

| ID | Requirement |
|---|---|
| H1 | When the split pane's width changes, the trailing pane keeps its width and the leading pane absorbs the difference. |
| H2 | The trailing width that is kept only changes on the initial layout and on a user drag of the divider. A container resize never changes it. |
| H3 | When the kept trailing width does not fit, the trailing pane is clamped and the kept width is restored as soon as the container grows again. |
| H4 | Pane widths exclude the divider: `leading + dividerThickness + trailing == splitViewWidth`. Minimum and maximum widths are respected exactly, not off by the divider thickness. |
| H5 | The initial trailing width is `trailingPaneWidth(_:)` when given, otherwise the width left by `leadingPaneWidth(_:)`, otherwise the trailing content's ideal width. All are clamped to the trailing minimum and maximum. |
| H6 | Pane widths come only from the split view and the pane limits. A pane's content size, such as `.frame(width:)` or a form's ideal width, never pushes a pane past its limits. |

### Trailing pane presentation contract

The trailing pane is shown and hidden by including or omitting the second of two children, for example `if isPanelPresented { Panel() }`.

| ID | Requirement |
|---|---|
| P1 | Adding the trailing child expands the trailing pane from `0` to the kept trailing width. Removing it collapses the pane to `0` and then removes it. |
| P2 | The expansion and collapse follow the SwiftUI transaction: inside `withAnimation` they run frame by frame along that animation's curve, otherwise they apply in one update. |
| P3 | While the trailing pane collapses, it keeps drawing its last content until it is removed. |
| P4 | Showing or hiding the trailing pane keeps the leading pane's hosting view, so the leading content's state survives. |
| P5 | Showing the trailing pane again restores the width it had when it was hidden, including a width the user dragged. |
| P6 | Trailing minimum and maximum widths apply to the shown pane only. During expansion and collapse the trailing width runs between `0` and the kept width. |
| P7 | Any other change in children, such as replacing the leading child or adding a third child, rebuilds the panes without animation, and the kept width is computed again. |

### Acceptance

| ID | Evidence |
|---|---|
| A1 | Shrinking and growing the container keeps the trailing width (H1, H3). |
| A2 | Clamped panes meet their minimum exactly (H4). |
| A3 | Removing and re-adding the trailing child without animation ends at width `0` / the kept width, and keeps the leading hosting view (P1, P2, P4, P5). |
| A4 | With `withAnimation`, the trailing width passes through intermediate values every frame for both show and hide, and the hidden pane is removed at the end (P1, P2, P3). |
| A5 | A user drag of the divider changes the kept width, and a later container resize keeps the dragged width (H2). |

## VSplitPane

`VSplitPane` lays out a top pane and an optional bottom pane, backed by `NSSplitView`. It follows every HSplitPane contract above with the axis turned: leading becomes top, trailing becomes bottom, and width becomes height (H1–H6, P1–P7). The bottom pane is shown and hidden by including or omitting the second of two children. `VSplitPaneTests` checks A1–A5, H5, and H6 for the vertical axis.

No contract here needs formal verification: the state is a single kept width and a presentation value with no concurrency.
