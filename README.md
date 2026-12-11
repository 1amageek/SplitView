# mac-component

mac-component is a small SwiftUI package for the pane layouts of macOS apps: a content area split into resizable panes, a side panel that slides in and out, and a bottom console. The panes are backed by `NSSplitView`, so they resize, drag, and keep their widths the way native macOS split views do.

![A sidebar app whose content area is split by HSplitPane, with a trailing panel on the right](docs/images/hsplit-pane.png)

![A sidebar app whose content area is split by VSplitPane into a timeline and a console, with a trailing panel on the right](docs/images/vsplit-pane.png)

These screenshots are the `macOS Sidebar H Split` and `macOS Sidebar V Split` previews in `Sources/MacComponent/MacSidebarPreview.swift`.

## Components

| Component | Purpose |
|---|---|
| `HSplitPane` | A leading/trailing split pane backed by `NSSplitView`. |
| `VSplitPane` | A top/bottom split pane backed by `NSSplitView`. |
| `CollapsibleView` | A main view with a collapsible bottom panel. |

## Requirements

- macOS 15.0+
- Swift 6.2+

## Installation

```swift
dependencies: [
    .package(url: "https://github.com/1amageek/mac-component.git", branch: "main")
]
```

```swift
.target(
    name: "YourApp",
    dependencies: [
        .product(name: "MacComponent", package: "mac-component")
    ]
)
```

## Split Panes

`HSplitPane` and `VSplitPane` use SwiftUI-style modifiers for pane limits. There are no public configuration objects.

```mermaid
flowchart LR
    A["HSplitPane"] --> B["Leading"]
    A --> C["Trailing"]
    D["VSplitPane"] --> E["Top"]
    D --> F["Bottom"]
```

The split divider is the standard AppKit `.thin` divider. The drag strip modifiers only expand the effective drag area; they do not change the visible divider color or thickness.

### HSplitPane

```swift
import MacComponent
import SwiftUI

HSplitPane {
    PrimaryView()
    DetailsView()
}
.leadingPaneWidth(minimum: 320, maximum: 640)
.trailingPaneWidth(280, minimum: 220, maximum: 360)
.dividerDragStrip(width: 10)
```

`HSplitPane` preserves the trailing pane width while the leading pane absorbs every container resize. The preserved width changes only when the user drags the divider. Pane widths come only from these modifiers: a pane's content size, such as `.frame(width:)`, never pushes a pane past its limits.

| Modifier | Default | Meaning |
|---|---:|---|
| `leadingPaneWidth(_:minimum:maximum:)` | None / `200` / No maximum | Initial, minimum, and maximum width for the leading pane. |
| `trailingPaneWidth(_:minimum:maximum:)` | Content ideal width / `80` / No maximum | Initial, minimum, and maximum width for the trailing pane. |
| `leadingPaneWidth(minimum:maximum:)` | `200` / No maximum | Minimum and maximum width for the leading pane. |
| `trailingPaneWidth(minimum:maximum:)` | `80` / No maximum | Minimum and maximum width for the trailing pane. |
| `dividerDragStrip(width:)` | `8` | Extra horizontal hit area for dragging the divider. |

### VSplitPane

```swift
import MacComponent
import SwiftUI

VSplitPane {
    EditorView()
    OutputView()
}
.topPaneHeight(minimum: 240, maximum: 520)
.bottomPaneHeight(180, minimum: 120, maximum: 260)
.dividerDragStrip(height: 10)
```

`VSplitPane` preserves the bottom pane height while the top pane absorbs every container resize. The preserved height changes only when the user drags the divider. Pane heights come only from these modifiers: a pane's content size, such as `.frame(height:)`, never pushes a pane past its limits.

Include or omit the second child to show or hide the bottom pane, for example `if showsConsole { ConsoleView() }`. It slides open and closed inside `withAnimation`, the same way as the side panels below.

| Modifier | Default | Meaning |
|---|---:|---|
| `topPaneHeight(_:minimum:maximum:)` | None / `200` / No maximum | Initial, minimum, and maximum height for the top pane. |
| `bottomPaneHeight(_:minimum:maximum:)` | Content ideal height / `80` / No maximum | Initial, minimum, and maximum height for the bottom pane. |
| `topPaneHeight(minimum:maximum:)` | `200` / No maximum | Minimum and maximum height for the top pane. |
| `bottomPaneHeight(minimum:maximum:)` | `80` / No maximum | Minimum and maximum height for the bottom pane. |
| `dividerDragStrip(height:)` | `8` | Extra vertical hit area for dragging the divider. |

## CollapsibleView

`CollapsibleView` uses `VSplitPane` while expanded. When collapsed, it keeps only the header visible below the main view.

```swift
CollapsibleView(isExpanded: $isExpanded) {
    CanvasView()
} content: {
    LogPanelView()
} header: {
    Label("Logs", systemImage: "terminal")
}
.topPaneHeight(minimum: 240)
.bottomPaneHeight(minimum: 120)
.collapsibleHeaderHeight(36)
```

The header remains visible when the bottom panel is collapsed.

| Modifier | Default | Meaning |
|---|---:|---|
| `collapsibleHeaderHeight(_:)` | `36` | Header bar height. |
| `collapsibleHeaderHorizontalPadding(_:)` | `10` | Horizontal padding inside the header. |
| `collapsibleToggleButton(systemImage:)` | `rectangle.bottomthird.inset.filled` | Toggle button symbol. |
| `collapsibleToggleHelp(expanded:collapsed:)` | `Hide Panel` / `Show Panel` | Toggle button help text. |

`CollapsibleView` also accepts the `VSplitPane` modifiers because those values flow through the environment.

## Side Panels

Show a side panel, such as an inspector, as the trailing pane of `HSplitPane`. Include or omit the second child to show or hide it:

```swift
HSplitPane {
    WorkspaceView()
    if showsInspector {
        InspectorView()
    }
}
.leadingPaneWidth(minimum: 400)
.trailingPaneWidth(280, minimum: 240, maximum: 360)
.toolbar {
    Button {
        withAnimation {
            showsInspector.toggle()
        }
    } label: {
        Image(systemName: "sidebar.trailing")
    }
}
```

| Behavior | Detail |
|---|---|
| Animation | Inside `withAnimation`, the panel slides open from zero width and slides closed to zero width along that animation's curve. Without an animation, it appears and disappears at once. |
| Width | The panel reopens at the width it had when it was hidden, including a width the user dragged. |
| Content | The leading pane keeps its state while the panel is shown and hidden, and the closing panel keeps drawing its content until it is removed. |

The full contract is in [SPEC.md](SPEC.md).

## Previews

The package includes previews for the split panes, collapsible panel, and sidebar compositions. Split-pane previews include zero-size pane cases so layout behavior can be checked when one side has no visible content.
