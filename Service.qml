pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    QuoteStore {
        id: quoteStore
    }

    Variants {
        model: Quickshell.screens
        delegate: QuoteOverlay {
            required property var modelData
            targetScreen: modelData
            store: quoteStore
            onEditorRequested: editorWindow.open = !editorWindow.open
        }
    }

    QuoteEditor {
        id: editorWindow
        store: quoteStore
    }

    // Optional CLI/keybind control via `omarchy-shell wallquotes next|prev|editor|preset <name>`
    IpcHandler {
        target: "wallquotes"
        function next(): void { quoteStore.nextQuote() }
        function prev(): void { quoteStore.prevQuote() }
        function editor(): void { editorWindow.open = !editorWindow.open }
        function preset(name: string): void { quoteStore.applyPreset(name) }
    }
}
