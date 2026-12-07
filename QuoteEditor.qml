pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

// qmllint disable uncreatable-type
PanelWindow {
    id: editor

    required property var store
    property bool open: false

    visible: open
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "erion-wallquotes-editor"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    property int activeTab: 0
    property int editingIndex: -1

    readonly property var colorSwatches: [
        "#f5f5f4", "#ffffff", "#f7d547", "#ffe81f", "#fab387",
        "#89b4fa", "#a6e3a1", "#cba6f7", "#a6adc8", "#181825"
    ]

    readonly property color uiAccent: store.followOmarchyTheme ? store.effectiveAccentColor : "#fab387"
    readonly property color uiAccentFill: Qt.rgba(uiAccent.r, uiAccent.g, uiAccent.b, 0.22)
    readonly property color uiAccentBorder: Qt.rgba(uiAccent.r, uiAccent.g, uiAccent.b, 0.68)

    onOpenChanged: {
        if (!open)
            cancelEdit()
    }

    function startEdit(idx, qText, qAuthor) {
        editingIndex = idx
        quoteInput.text = qText
        authorInput.text = qAuthor
        quoteInput.forceActiveFocus()
    }

    function cancelEdit() {
        editingIndex = -1
        quoteInput.text = ""
        authorInput.text = ""
    }

    Shortcut {
        sequence: "Escape"
        enabled: editor.open
        onActivated: {
            if (editor.editingIndex >= 0)
                editor.cancelEdit()
            else
                editor.open = false
        }
    }

    Item {
        anchors.fill: parent

        // Click outside to close
        MouseArea {
            anchors.fill: parent
            onClicked: editor.open = false
        }

        Rectangle {
            id: modal
            anchors.centerIn: parent
            width: Math.min(548, parent.width - 32)
            height: Math.min(680, parent.height - 48)
            radius: 16
            color: "#f211111b"
            border.width: 1
            border.color: "#33ffffff"

            // Block outside-click handler inside modal
            MouseArea { anchors.fill: parent }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 14

                // Header + Tabs
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: "WallQuotes"
                        textFormat: Text.PlainText
                        color: "#f5f5f4"
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                    }

                    Rectangle {
                        visible: editor.activeTab === 1
                        implicitWidth: presetTagText.implicitWidth + 14
                        implicitHeight: 22
                        radius: 11
                        color: editor.store.themePreset === "custom" ? "#22ffffff" : editor.uiAccentFill
                        border.width: 1
                        border.color: editor.store.themePreset === "custom" ? "#38ffffff" : editor.uiAccentBorder

                        Text {
                            id: presetTagText
                            anchors.centerIn: parent
                            textFormat: Text.PlainText
                            text: {
                                const p = editor.store.themePreset
                                if (p === "omarchy") return "Omarchy"
                                if (p === "cinema") return "Cinema"
                                if (p === "star-wars") return "Star Wars"
                                if (p === "minimal") return "Minimal"
                                return "Custom"
                            }
                            color: "#e4e4e7"
                            font.pixelSize: 11
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Row {
                        spacing: 6
                        Repeater {
                            model: ["Quotes", "Style"]
                            Rectangle {
                                id: tabBtn
                                required property string modelData
                                required property int index
                                implicitWidth: 74
                                implicitHeight: 28
                                radius: 8
                                color: editor.activeTab === tabBtn.index ? editor.uiAccentFill : "#18ffffff"
                                border.width: 1
                                border.color: editor.activeTab === tabBtn.index ? editor.uiAccentBorder : "transparent"
                                Text {
                                    anchors.centerIn: parent
                                    text: tabBtn.modelData
                                    textFormat: Text.PlainText
                                    color: editor.activeTab === tabBtn.index ? "#f5f5f4" : "#a6adc8"
                                    font.pixelSize: 13
                                    font.weight: editor.activeTab === tabBtn.index ? Font.DemiBold : Font.Normal
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: editor.activeTab = tabBtn.index
                                }
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: 28
                        implicitHeight: 28
                        radius: 8
                        color: "#18ffffff"
                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            textFormat: Text.PlainText
                            color: "#a6adc8"
                            font.pixelSize: 13
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: editor.open = false
                        }
                    }
                }

                // TAB 0: QUOTES MANAGER
                ColumnLayout {
                    visible: editor.activeTab === 0
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    TextField {
                        id: quoteInput
                        Layout.fillWidth: true
                        placeholderText: editor.editingIndex >= 0 ? "Edit quote text..." : "Enter a new quote..."
                        placeholderTextColor: "#6c7086"
                        color: "#f5f5f4"
                        font.pixelSize: 13
                        padding: 10
                        background: Rectangle {
                            radius: 8
                            color: "#1cffffff"
                            border.width: 1
                            border.color: quoteInput.activeFocus ? editor.uiAccentBorder : "#22ffffff"
                        }
                        onAccepted: authorInput.forceActiveFocus()
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        TextField {
                            id: authorInput
                            Layout.fillWidth: true
                            placeholderText: "Author (optional)"
                            placeholderTextColor: "#6c7086"
                            color: "#f5f5f4"
                            font.pixelSize: 13
                            padding: 10
                            background: Rectangle {
                                radius: 8
                                color: "#1cffffff"
                                border.width: 1
                                border.color: authorInput.activeFocus ? editor.uiAccentBorder : "#22ffffff"
                            }
                            onAccepted: addBtn.triggerSubmit()
                        }

                        Rectangle {
                            visible: editor.editingIndex >= 0
                            implicitWidth: 68
                            implicitHeight: 38
                            radius: 8
                            color: "#20ffffff"
                            Text {
                                anchors.centerIn: parent
                                text: "Cancel"
                                textFormat: Text.PlainText
                                color: "#cdd6f4"
                                font.pixelSize: 12
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: editor.cancelEdit()
                            }
                        }

                        Rectangle {
                            id: addBtn
                            implicitWidth: 84
                            implicitHeight: 38
                            radius: 8
                            color: "#fab387"
                            function triggerSubmit() {
                                if (quoteInput.text.trim().length === 0) return
                                if (editor.editingIndex >= 0) {
                                    editor.store.updateQuote(editor.editingIndex, quoteInput.text, authorInput.text)
                                    editor.cancelEdit()
                                } else {
                                    editor.store.addQuote(quoteInput.text, authorInput.text)
                                    quoteInput.text = ""
                                    authorInput.text = ""
                                }
                            }
                            Text {
                                anchors.centerIn: parent
                                text: editor.editingIndex >= 0 ? "Save" : "+ Add"
                                textFormat: Text.PlainText
                                color: "#11111b"
                                font.weight: Font.Bold
                                font.pixelSize: 13
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: addBtn.triggerSubmit()
                            }
                        }
                    }

                    ListView {
                        id: quotesList
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 6
                        model: editor.store.quotes

                        delegate: Rectangle {
                            id: quoteItem
                            required property var modelData
                            required property int index
                            readonly property string itemText: (modelData && modelData.text) ? String(modelData.text) : ""
                            readonly property string itemAuthor: (modelData && modelData.author) ? String(modelData.author) : ""

                            width: quotesList.width
                            height: itemRow.implicitHeight + 16
                            radius: 8
                            color: quoteItem.index === editor.store.currentIndex ? editor.uiAccentFill : "#12ffffff"
                            border.width: 1
                            border.color: quoteItem.index === editor.editingIndex
                                ? "#fab387"
                                : (quoteItem.index === editor.store.currentIndex ? editor.uiAccentBorder : "#18ffffff")

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: editor.store.selectQuote(quoteItem.index)
                            }

                            RowLayout {
                                id: itemRow
                                anchors.fill: parent
                                anchors.margins: 8
                                spacing: 8

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text {
                                        Layout.fillWidth: true
                                        text: quoteItem.itemText
                                        textFormat: Text.PlainText
                                        color: "#f5f5f4"
                                        font.pixelSize: 13
                                        wrapMode: Text.WordWrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        visible: quoteItem.itemAuthor.length > 0
                                        text: "— " + quoteItem.itemAuthor
                                        textFormat: Text.PlainText
                                        color: "#a6adc8"
                                        font.pixelSize: 11
                                        font.italic: true
                                    }
                                }

                                Rectangle {
                                    implicitWidth: 26
                                    implicitHeight: 26
                                    radius: 6
                                    color: editArea.containsMouse ? "#33ffffff" : "#18ffffff"
                                    Text {
                                        anchors.centerIn: parent
                                        text: "✎"
                                        textFormat: Text.PlainText
                                        color: "#cdd6f4"
                                        font.pixelSize: 13
                                    }
                                    MouseArea {
                                        id: editArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: editor.startEdit(quoteItem.index, quoteItem.itemText, quoteItem.itemAuthor)
                                    }
                                }

                                Rectangle {
                                    implicitWidth: 26
                                    implicitHeight: 26
                                    radius: 6
                                    color: delArea.containsMouse ? "#55f38ba8" : "#18ffffff"
                                    Text {
                                        anchors.centerIn: parent
                                        text: "×"
                                        textFormat: Text.PlainText
                                        color: "#f38ba8"
                                        font.pixelSize: 15
                                    }
                                    MouseArea {
                                        id: delArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (editor.editingIndex === quoteItem.index)
                                                editor.cancelEdit()
                                            else if (editor.editingIndex > quoteItem.index)
                                                editor.editingIndex -= 1
                                            editor.store.removeQuote(quoteItem.index)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // TAB 1: STYLE & ANIMATION
                Flickable {
                    id: styleFlick
                    visible: editor.activeTab === 1
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentWidth: width
                    contentHeight: styleCol.implicitHeight + 8
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                    }

                    ColumnLayout {
                        id: styleCol
                        width: styleFlick.width - 10
                        spacing: 14

                        // ── 1. THEME PRESETS + FOLLOW OMARCHY THEME ──
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 7

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "Theme Presets"
                                    textFormat: Text.PlainText
                                    color: "#a6adc8"
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    visible: editor.store.themePreset === "custom"
                                    text: "Active: Custom"
                                    textFormat: Text.PlainText
                                    color: "#9399b2"
                                    font.pixelSize: 11
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Repeater {
                                    model: [
                                        { id: "omarchy", label: "Omarchy" },
                                        { id: "cinema", label: "Classic Cinema" },
                                        { id: "star-wars", label: "Star Wars" },
                                        { id: "minimal", label: "Minimal" }
                                    ]
                                    Rectangle {
                                        id: presetBtn
                                        required property var modelData
                                        readonly property string pid: modelData.id ? String(modelData.id) : ""
                                        readonly property bool active: editor.store.themePreset === pid
                                        Layout.fillWidth: true
                                        implicitHeight: 32
                                        radius: 8
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#20ffffff"

                                        Text {
                                            anchors.centerIn: parent
                                            text: presetBtn.modelData.label ? String(presetBtn.modelData.label) : ""
                                            textFormat: Text.PlainText
                                            color: presetBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 12
                                            font.weight: presetBtn.active ? Font.DemiBold : Font.Normal
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: editor.store.applyPreset(presetBtn.pid)
                                        }
                                    }
                                }
                            }

                            // Follow Omarchy Theme live sync toggle
                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 34
                                radius: 8
                                color: editor.store.followOmarchyTheme ? editor.uiAccentFill : "#14ffffff"
                                border.width: 1
                                border.color: editor.store.followOmarchyTheme ? editor.uiAccentBorder : "#1effffff"

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 12
                                    spacing: 8

                                    Text {
                                        text: editor.store.followOmarchyTheme
                                            ? "✓ Follow Omarchy Theme (live sync active)"
                                            : "Follow Omarchy Theme"
                                        textFormat: Text.PlainText
                                        color: editor.store.followOmarchyTheme ? "#ffffff" : "#cdd6f4"
                                        font.pixelSize: 12
                                        font.weight: editor.store.followOmarchyTheme ? Font.DemiBold : Font.Normal
                                    }

                                    Item { Layout.fillWidth: true }

                                    Row {
                                        spacing: 4
                                        Rectangle { implicitWidth: 12; implicitHeight: 12; radius: 6; color: editor.store.omarchyTextColor; border.width: 1; border.color: "#44ffffff" }
                                        Rectangle { implicitWidth: 12; implicitHeight: 12; radius: 6; color: editor.store.omarchyMutedColor; border.width: 1; border.color: "#44ffffff" }
                                        Rectangle { implicitWidth: 12; implicitHeight: 12; radius: 6; color: editor.store.omarchyAccentColor; border.width: 1; border.color: "#44ffffff" }
                                        Rectangle { implicitWidth: 12; implicitHeight: 12; radius: 6; color: editor.store.omarchyBgBaseColor; border.width: 1; border.color: "#44ffffff" }
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: editor.store.setFollowOmarchy(!editor.store.followOmarchyTheme)
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#1cffffff" }

                        // ── 2. CONTAINER, BORDER & SHADOWS ──
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "Container & Legibility"
                                textFormat: Text.PlainText
                                color: "#a6adc8"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }

                            // Container Style selector: none | glass | accent-bar | frame
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Repeater {
                                    model: [
                                        { id: "none", label: "None (Float)" },
                                        { id: "glass", label: "Glass" },
                                        { id: "accent-bar", label: "Accent Bar" },
                                        { id: "frame", label: "Frame" }
                                    ]
                                    Rectangle {
                                        id: containerBtn
                                        required property var modelData
                                        readonly property string cid: modelData.id ? String(modelData.id) : ""
                                        readonly property bool active: editor.store.containerStyle === cid
                                        Layout.fillWidth: true
                                        implicitHeight: 30
                                        radius: 8
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#1cffffff"

                                        Text {
                                            anchors.centerIn: parent
                                            text: containerBtn.modelData.label ? String(containerBtn.modelData.label) : ""
                                            textFormat: Text.PlainText
                                            color: containerBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                editor.store.containerStyle = containerBtn.cid
                                                if (containerBtn.cid === "frame" && !editor.store.showBorder)
                                                    editor.store.showBorder = true
                                                editor.store.markCustom()
                                            }
                                        }
                                    }
                                }
                            }

                            // Accent Bar side selector (left | right)
                            RowLayout {
                                visible: editor.store.containerStyle === "accent-bar"
                                Layout.fillWidth: true
                                spacing: 8
                                Text {
                                    text: "Accent Side"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 110
                                }
                                Repeater {
                                    model: [
                                        { id: "left", label: "Left Line" },
                                        { id: "right", label: "Right Line" }
                                    ]
                                    Rectangle {
                                        id: sideBtn
                                        required property var modelData
                                        readonly property string sid: modelData.id ? String(modelData.id) : "left"
                                        readonly property bool active: editor.store.accentBarSide === sid
                                        implicitWidth: 96
                                        implicitHeight: 28
                                        radius: 7
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#1cffffff"
                                        Text {
                                            anchors.centerIn: parent
                                            text: sideBtn.modelData.label ? String(sideBtn.modelData.label) : ""
                                            textFormat: Text.PlainText
                                            color: sideBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                editor.store.accentBarSide = sideBtn.sid
                                                editor.store.markCustom()
                                            }
                                        }
                                    }
                                }
                            }

                            // Show Border toggle + Glass Opacity & Corner Radius sliders
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Rectangle {
                                    implicitWidth: 132
                                    implicitHeight: 30
                                    radius: 8
                                    color: editor.store.showBorder ? editor.uiAccentFill : "#14ffffff"
                                    border.width: 1
                                    border.color: editor.store.showBorder ? editor.uiAccentBorder : "#1cffffff"
                                    opacity: (editor.store.containerStyle === "glass" || editor.store.containerStyle === "frame") ? 1.0 : 0.55

                                    Text {
                                        anchors.centerIn: parent
                                        text: editor.store.showBorder ? "✓ Show Border" : "Border Off"
                                        textFormat: Text.PlainText
                                        color: "#f5f5f4"
                                        font.pixelSize: 12
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            editor.store.showBorder = !editor.store.showBorder
                                            editor.store.markCustom()
                                        }
                                    }
                                }

                                Text {
                                    text: "Radius: " + editor.store.cornerRadius + "px"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 84
                                }

                                Slider {
                                    id: radiusSlider
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 32
                                    stepSize: 1
                                    value: editor.store.cornerRadius
                                    onMoved: {
                                        editor.store.cornerRadius = Math.round(radiusSlider.value)
                                        editor.store.markCustom()
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                opacity: editor.store.containerStyle === "glass" ? 1.0 : 0.55
                                Text {
                                    text: "Backdrop Opacity: " + Math.round(editor.store.bgOpacity * 100) + "%"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 156
                                }
                                Slider {
                                    id: bgOpacitySlider
                                    Layout.fillWidth: true
                                    from: 0.0
                                    to: 1.0
                                    stepSize: 0.02
                                    value: editor.store.bgOpacity
                                    onMoved: {
                                        editor.store.bgOpacity = Math.round(bgOpacitySlider.value * 100) / 100
                                        editor.store.markCustom()
                                    }
                                }
                            }

                            // Text Shadow / Outline selector: none | soft-shadow | cinema-outline
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Text Shadow"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 88
                                }
                                Repeater {
                                    model: [
                                        { id: "none", label: "None" },
                                        { id: "soft-shadow", label: "Soft Shadow" },
                                        { id: "cinema-outline", label: "Cinema Outline" }
                                    ]
                                    Rectangle {
                                        id: shadowBtn
                                        required property var modelData
                                        readonly property string eid: modelData.id ? String(modelData.id) : "none"
                                        readonly property bool active: editor.store.textEffect === eid
                                        Layout.fillWidth: true
                                        implicitHeight: 30
                                        radius: 8
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#1cffffff"
                                        Text {
                                            anchors.centerIn: parent
                                            text: shadowBtn.modelData.label ? String(shadowBtn.modelData.label) : ""
                                            textFormat: Text.PlainText
                                            color: shadowBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                editor.store.textEffect = shadowBtn.eid
                                                editor.store.markCustom()
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#1cffffff" }

                        // ── 3. COLORS ──
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "Colors"
                                    textFormat: Text.PlainText
                                    color: "#a6adc8"
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    visible: editor.store.followOmarchyTheme
                                    text: "Synced to Omarchy (pick swatch to override)"
                                    textFormat: Text.PlainText
                                    color: "#9399b2"
                                    font.pixelSize: 11
                                }
                            }

                            // Quote color swatches + hex
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Quote"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 52
                                }
                                Repeater {
                                    model: editor.colorSwatches
                                    Rectangle {
                                        id: quoteSwatch
                                        required property string modelData
                                        readonly property bool selected: !editor.store.followOmarchyTheme && editor.store.textColor.toLowerCase() === modelData
                                        implicitWidth: 22
                                        implicitHeight: 22
                                        radius: 11
                                        color: quoteSwatch.modelData
                                        border.width: selected ? 2 : 1
                                        border.color: selected ? "#fab387" : "#44ffffff"
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: editor.store.setManualColor("text", quoteSwatch.modelData)
                                        }
                                    }
                                }
                                Item { Layout.fillWidth: true }
                                TextField {
                                    id: quoteColorInput
                                    Layout.preferredWidth: 82
                                    text: editor.store.followOmarchyTheme ? editor.store.effectiveTextColor.toString() : editor.store.textColor
                                    color: "#f5f5f4"
                                    font.pixelSize: 12
                                    padding: 6
                                    background: Rectangle { radius: 6; color: "#1cffffff" }
                                    onEditingFinished: editor.store.setManualColor("text", quoteColorInput.text.trim())
                                }
                            }

                            // Author color swatches + hex
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Author"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 52
                                }
                                Repeater {
                                    model: editor.colorSwatches
                                    Rectangle {
                                        id: authorSwatch
                                        required property string modelData
                                        readonly property bool selected: !editor.store.followOmarchyTheme && editor.store.authorColor.toLowerCase() === modelData
                                        implicitWidth: 22
                                        implicitHeight: 22
                                        radius: 11
                                        color: authorSwatch.modelData
                                        border.width: selected ? 2 : 1
                                        border.color: selected ? "#fab387" : "#44ffffff"
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: editor.store.setManualColor("author", authorSwatch.modelData)
                                        }
                                    }
                                }
                                Item { Layout.fillWidth: true }
                                TextField {
                                    id: authorColorInput
                                    Layout.preferredWidth: 82
                                    text: editor.store.followOmarchyTheme ? editor.store.effectiveAuthorColor.toString() : editor.store.authorColor
                                    color: "#f5f5f4"
                                    font.pixelSize: 12
                                    padding: 6
                                    background: Rectangle { radius: 6; color: "#1cffffff" }
                                    onEditingFinished: editor.store.setManualColor("author", authorColorInput.text.trim())
                                }
                            }

                            // Accent color swatches + hex
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Accent"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 52
                                }
                                Repeater {
                                    model: editor.colorSwatches
                                    Rectangle {
                                        id: accentSwatch
                                        required property string modelData
                                        readonly property bool selected: !editor.store.followOmarchyTheme && editor.store.accentColor.toLowerCase() === modelData
                                        implicitWidth: 22
                                        implicitHeight: 22
                                        radius: 11
                                        color: accentSwatch.modelData
                                        border.width: selected ? 2 : 1
                                        border.color: selected ? "#fab387" : "#44ffffff"
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: editor.store.setManualColor("accent", accentSwatch.modelData)
                                        }
                                    }
                                }
                                Item { Layout.fillWidth: true }
                                TextField {
                                    id: accentColorInput
                                    Layout.preferredWidth: 82
                                    text: editor.store.followOmarchyTheme ? editor.store.effectiveAccentColor.toString() : editor.store.accentColor
                                    color: "#f5f5f4"
                                    font.pixelSize: 12
                                    padding: 6
                                    background: Rectangle { radius: 6; color: "#1cffffff" }
                                    onEditingFinished: editor.store.setManualColor("accent", accentColorInput.text.trim())
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#1cffffff" }

                        // ── 4. TYPOGRAPHY & LAYOUT ──
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "Typography & Layout"
                                textFormat: Text.PlainText
                                color: "#a6adc8"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }

                            // Font family + size
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Font"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 52
                                }
                                Repeater {
                                    model: ["Sans", "Serif", "Monospace"]
                                    Rectangle {
                                        id: fontBtn
                                        required property string modelData
                                        readonly property bool active: editor.store.fontFamily === modelData
                                        implicitWidth: 80
                                        implicitHeight: 28
                                        radius: 7
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#1cffffff"
                                        Text {
                                            anchors.centerIn: parent
                                            text: fontBtn.modelData
                                            textFormat: Text.PlainText
                                            color: fontBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                editor.store.fontFamily = fontBtn.modelData
                                                editor.store.markCustom()
                                            }
                                        }
                                    }
                                }
                                Item { Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: 28
                                    implicitHeight: 28
                                    radius: 7
                                    color: "#18ffffff"
                                    Text { anchors.centerIn: parent; text: "−"; textFormat: Text.PlainText; color: "#f5f5f4" }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            editor.store.fontSize = Math.max(14, editor.store.fontSize - 2)
                                            editor.store.markCustom()
                                        }
                                    }
                                }
                                Text {
                                    text: editor.store.fontSize + "px"
                                    textFormat: Text.PlainText
                                    color: "#f5f5f4"
                                    font.pixelSize: 12
                                }
                                Rectangle {
                                    implicitWidth: 28
                                    implicitHeight: 28
                                    radius: 7
                                    color: "#18ffffff"
                                    Text { anchors.centerIn: parent; text: "+"; textFormat: Text.PlainText; color: "#f5f5f4" }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            editor.store.fontSize = Math.min(72, editor.store.fontSize + 2)
                                            editor.store.markCustom()
                                        }
                                    }
                                }
                            }

                            // Custom font family input
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Family"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 52
                                }
                                TextField {
                                    id: customFontInput
                                    Layout.fillWidth: true
                                    text: editor.store.fontFamily
                                    placeholderText: "e.g. JetBrainsMono Nerd Font, Cinzel, Inter..."
                                    placeholderTextColor: "#6c7086"
                                    color: "#f5f5f4"
                                    font.pixelSize: 12
                                    padding: 6
                                    background: Rectangle { radius: 6; color: "#1cffffff" }
                                    onEditingFinished: {
                                        if (customFontInput.text.trim().length > 0) {
                                            editor.store.fontFamily = customFontInput.text.trim()
                                            editor.store.markCustom()
                                        }
                                    }
                                }
                            }

                            // Font Weight selector: Light | Normal | Medium | Bold
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Weight"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 52
                                }
                                Repeater {
                                    model: [
                                        { id: "light", label: "Light" },
                                        { id: "normal", label: "Normal" },
                                        { id: "medium", label: "Medium" },
                                        { id: "bold", label: "Bold" }
                                    ]
                                    Rectangle {
                                        id: weightBtn
                                        required property var modelData
                                        readonly property string wid: modelData.id ? String(modelData.id) : "medium"
                                        readonly property bool active: editor.store.fontWeight === wid
                                        Layout.fillWidth: true
                                        implicitHeight: 28
                                        radius: 7
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#1cffffff"
                                        Text {
                                            anchors.centerIn: parent
                                            text: weightBtn.modelData.label ? String(weightBtn.modelData.label) : ""
                                            textFormat: Text.PlainText
                                            color: weightBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                editor.store.fontWeight = weightBtn.wid
                                                editor.store.markCustom()
                                            }
                                        }
                                    }
                                }
                            }

                            // Uppercase, Italic & Alignment row
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Rectangle {
                                    implicitWidth: 98
                                    implicitHeight: 28
                                    radius: 7
                                    color: editor.store.uppercase ? editor.uiAccentFill : "#14ffffff"
                                    border.width: 1
                                    border.color: editor.store.uppercase ? editor.uiAccentBorder : "#1cffffff"
                                    Text {
                                        anchors.centerIn: parent
                                        text: editor.store.uppercase ? "✓ UPPERCASE" : "UPPERCASE"
                                        textFormat: Text.PlainText
                                        color: editor.store.uppercase ? "#ffffff" : "#cdd6f4"
                                        font.pixelSize: 11
                                        font.weight: Font.DemiBold
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            editor.store.uppercase = !editor.store.uppercase
                                            editor.store.markCustom()
                                        }
                                    }
                                }

                                Rectangle {
                                    implicitWidth: 74
                                    implicitHeight: 28
                                    radius: 7
                                    color: editor.store.italic ? editor.uiAccentFill : "#14ffffff"
                                    border.width: 1
                                    border.color: editor.store.italic ? editor.uiAccentBorder : "#1cffffff"
                                    Text {
                                        anchors.centerIn: parent
                                        text: editor.store.italic ? "✓ Italic" : "Italic"
                                        textFormat: Text.PlainText
                                        color: editor.store.italic ? "#ffffff" : "#cdd6f4"
                                        font.pixelSize: 12
                                        font.italic: true
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            editor.store.italic = !editor.store.italic
                                            editor.store.markCustom()
                                        }
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                Repeater {
                                    model: [
                                        { id: "left", label: "Left" },
                                        { id: "center", label: "Center" },
                                        { id: "right", label: "Right" }
                                    ]
                                    Rectangle {
                                        id: alignBtn
                                        required property var modelData
                                        readonly property string aid: modelData.id ? String(modelData.id) : "center"
                                        readonly property bool active: editor.store.textAlign === aid
                                        implicitWidth: 62
                                        implicitHeight: 28
                                        radius: 7
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#1cffffff"
                                        Text {
                                            anchors.centerIn: parent
                                            text: alignBtn.modelData.label ? String(alignBtn.modelData.label) : ""
                                            textFormat: Text.PlainText
                                            color: alignBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                editor.store.textAlign = alignBtn.aid
                                                editor.store.markCustom()
                                            }
                                        }
                                    }
                                }
                            }

                            // Letter Spacing slider (-1.0 to 6.0 px)
                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    readonly property real ls: editor.store.letterSpacing
                                    text: "Letter Spacing: " + (ls > 0 ? "+" : "") + ls.toFixed(1) + " px"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 156
                                }
                                Slider {
                                    id: trackingSlider
                                    Layout.fillWidth: true
                                    from: -1.0
                                    to: 6.0
                                    stepSize: 0.2
                                    value: editor.store.letterSpacing
                                    onMoved: {
                                        editor.store.letterSpacing = Math.round(trackingSlider.value * 10) / 10
                                        editor.store.markCustom()
                                    }
                                }
                            }

                            // Max card width
                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: "Max Width: " + editor.store.maxWidth + " px"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 156
                                }
                                Slider {
                                    id: widthSlider
                                    Layout.fillWidth: true
                                    from: 320
                                    to: 1200
                                    stepSize: 20
                                    value: editor.store.maxWidth
                                    onMoved: {
                                        editor.store.maxWidth = Math.round(widthSlider.value)
                                        editor.store.markCustom()
                                    }
                                }
                            }
                        }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#1cffffff" }

                        // ── 5. MOTION, POSITION & ROTATION ──
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "Motion & Position"
                                textFormat: Text.PlainText
                                color: "#a6adc8"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Repeater {
                                    model: [
                                        { id: "typewriter", label: "Typewriter" },
                                        { id: "fade", label: "Fade" },
                                        { id: "cinema-fade", label: "Cinema" },
                                        { id: "star-wars-crawl", label: "Star Wars" },
                                        { id: "instant", label: "Instant" }
                                    ]
                                    Rectangle {
                                        id: animBtn
                                        required property var modelData
                                        readonly property string mid: modelData.id ? String(modelData.id) : "fade"
                                        readonly property bool active: editor.store.animationMode === mid
                                        Layout.fillWidth: true
                                        implicitHeight: 30
                                        radius: 8
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#1cffffff"
                                        Text {
                                            anchors.centerIn: parent
                                            text: animBtn.modelData.label ? String(animBtn.modelData.label) : ""
                                            textFormat: Text.PlainText
                                            color: animBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 11
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                editor.store.animationMode = animBtn.mid
                                                editor.store.markCustom()
                                            }
                                        }
                                    }
                                }
                            }

                            // Typewriter speed
                            RowLayout {
                                visible: editor.store.animationMode === "typewriter"
                                Layout.fillWidth: true
                                Text {
                                    text: "Type Speed: " + editor.store.typeSpeed + " ms/char"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 156
                                }
                                Slider {
                                    id: speedSlider
                                    Layout.fillWidth: true
                                    from: 15
                                    to: 110
                                    stepSize: 5
                                    value: editor.store.typeSpeed
                                    onMoved: {
                                        editor.store.typeSpeed = Math.round(speedSlider.value)
                                        editor.store.markCustom()
                                    }
                                }
                            }

                            // Position lock + Center Horizontally
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: 32
                                    radius: 8
                                    color: editor.store.locked ? "#30f38ba8" : "#14ffffff"
                                    border.width: 1
                                    border.color: editor.store.locked ? "#66f38ba8" : "#1cffffff"
                                    Text {
                                        anchors.centerIn: parent
                                        text: editor.store.locked ? "🔒 Position Locked" : "🔓 Drag Unlocked"
                                        textFormat: Text.PlainText
                                        color: "#f5f5f4"
                                        font.pixelSize: 12
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: editor.store.locked = !editor.store.locked
                                    }
                                }

                                Rectangle {
                                    implicitWidth: 164
                                    implicitHeight: 32
                                    radius: 8
                                    color: "#18ffffff"
                                    border.width: 1
                                    border.color: "#24ffffff"
                                    Text {
                                        anchors.centerIn: parent
                                        text: "⌖ Center Horizontally"
                                        textFormat: Text.PlainText
                                        color: "#cdd6f4"
                                        font.pixelSize: 12
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: editor.store.centerHorizontally()
                                    }
                                }
                            }

                            // Auto-rotate interval
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6
                                Text {
                                    text: "Auto-rotate"
                                    textFormat: Text.PlainText
                                    color: "#cdd6f4"
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 84
                                }
                                Repeater {
                                    model: [
                                        { label: "Off", val: 0 },
                                        { label: "5m", val: 5 },
                                        { label: "15m", val: 15 },
                                        { label: "30m", val: 30 },
                                        { label: "60m", val: 60 }
                                    ]
                                    Rectangle {
                                        id: rotateBtn
                                        required property var modelData
                                        readonly property bool active: editor.store.autoRotateMin === modelData.val
                                        Layout.fillWidth: true
                                        implicitHeight: 28
                                        radius: 7
                                        color: active ? editor.uiAccentFill : "#14ffffff"
                                        border.width: 1
                                        border.color: active ? editor.uiAccentBorder : "#1cffffff"
                                        Text {
                                            anchors.centerIn: parent
                                            text: rotateBtn.modelData.label ? String(rotateBtn.modelData.label) : ""
                                            textFormat: Text.PlainText
                                            color: rotateBtn.active ? "#ffffff" : "#cdd6f4"
                                            font.pixelSize: 12
                                        }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: editor.store.autoRotateMin = rotateBtn.modelData.val
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
// qmllint enable uncreatable-type
