pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland

// qmllint disable uncreatable-type
PanelWindow {
    id: win

    required property var targetScreen
    required property var store
    signal editorRequested()

    screen: targetScreen
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "erion-wallquotes"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    property bool isDragging: false
    property real dragX: 0
    property real dragY: 0
    property int charIndex: 0

    // Transform state for smooth non-jittering transitions
    property real animOffsetY: 0.0
    property real crawlTiltAngle: 0.0
    property real crawlScale: 1.0

    // Click-through everywhere except the quote area; temporarily full-screen while dragging
    mask: isDragging ? null : cardMask

    Region {
        id: cardMask
        item: quoteCard
    }

    readonly property string rawFullText: (store && store.currentQuote && store.currentQuote.text) ? String(store.currentQuote.text) : ""
    readonly property string rawFullAuthor: (store && store.currentQuote && store.currentQuote.author) ? String(store.currentQuote.author) : ""
    readonly property string displayFullText: store.uppercase ? rawFullText.toUpperCase() : rawFullText
    readonly property string displayFullAuthor: store.uppercase ? rawFullAuthor.toUpperCase() : rawFullAuthor
    readonly property bool isTyping: store.animationMode === "typewriter" && charIndex < displayFullText.length

    readonly property int authorPixelSize: Math.max(12, Math.round(store.fontSize * 0.56))
    readonly property bool authorIsItalic: store.uppercase ? store.italic : true
    readonly property int authorWeightEnum: store.fontWeight === "bold" ? Font.DemiBold : Font.Normal
    readonly property real authorLetterSpacing: store.letterSpacing * 0.75

    TextMetrics {
        id: quoteMetrics
        font.family: win.store.fontFamily
        font.pixelSize: win.store.fontSize
        font.weight: win.store.effectiveFontWeightEnum
        font.italic: win.store.italic
        font.letterSpacing: win.store.letterSpacing
        text: win.displayFullText
    }

    TextMetrics {
        id: authorMetrics
        font.family: win.store.fontFamily
        font.pixelSize: win.authorPixelSize
        font.weight: win.authorWeightEnum
        font.italic: win.authorIsItalic
        font.letterSpacing: win.authorLetterSpacing
        text: win.displayFullAuthor.length > 0 ? ("— " + win.displayFullAuthor) : ""
    }

    function stopAllAnimations() {
        typeTimer.stop()
        authorRevealAnim.stop()
        fadeAnim.stop()
        cinemaFadeAnim.stop()
        crawlAnim.stop()
    }

    function restartAnimation() {
        stopAllAnimations()
        const mode = store.animationMode
        if (mode === "typewriter") {
            charIndex = 0
            animOffsetY = 0.0
            crawlTiltAngle = 0.0
            crawlScale = 1.0
            quoteText.opacity = 1.0
            authorText.opacity = 0.0
            typeTimer.restart()
        } else if (mode === "fade") {
            charIndex = displayFullText.length
            animOffsetY = 6.0
            crawlTiltAngle = 0.0
            crawlScale = 1.0
            quoteText.opacity = 0.0
            authorText.opacity = 0.0
            fadeAnim.restart()
        } else if (mode === "cinema-fade") {
            charIndex = displayFullText.length
            animOffsetY = 0.0
            crawlTiltAngle = 0.0
            crawlScale = 1.0
            quoteText.opacity = 0.0
            authorText.opacity = 0.0
            cinemaFadeAnim.restart()
        } else if (mode === "star-wars-crawl") {
            charIndex = displayFullText.length
            animOffsetY = 64.0
            crawlTiltAngle = 36.0
            crawlScale = 1.08
            quoteText.opacity = 0.0
            authorText.opacity = 0.0
            crawlAnim.restart()
        } else {
            charIndex = displayFullText.length
            animOffsetY = 0.0
            crawlTiltAngle = 0.0
            crawlScale = 1.0
            quoteText.opacity = 1.0
            authorText.opacity = 0.88
        }
    }

    onRawFullTextChanged: restartAnimation()
    Component.onCompleted: restartAnimation()

    Connections {
        target: win.store
        function onAnimationModeChanged() { win.restartAnimation() }
        function onUppercaseChanged() {
            if (win.store.animationMode !== "typewriter" || !win.isTyping)
                win.charIndex = win.displayFullText.length
        }
    }

    Timer {
        id: typeTimer
        interval: Math.max(10, win.store.typeSpeed)
        repeat: true
        onTriggered: {
            if (win.charIndex < win.displayFullText.length) {
                win.charIndex += 1
            } else {
                stop()
                authorRevealAnim.restart()
            }
        }
    }

    NumberAnimation {
        id: authorRevealAnim
        target: authorText
        property: "opacity"
        from: 0.0
        to: 0.88
        duration: 260
        easing.type: Easing.OutCubic
    }

    ParallelAnimation {
        id: fadeAnim
        NumberAnimation {
            target: quoteText
            property: "opacity"
            from: 0.0
            to: 1.0
            duration: 340
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: authorText
            property: "opacity"
            from: 0.0
            to: 0.88
            duration: 440
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: win
            property: "animOffsetY"
            from: 6.0
            to: 0.0
            duration: 360
            easing.type: Easing.OutCubic
        }
    }

    ParallelAnimation {
        id: cinemaFadeAnim
        NumberAnimation {
            target: quoteText
            property: "opacity"
            from: 0.0
            to: 1.0
            duration: 1100
            easing.type: Easing.InOutSine
        }
        SequentialAnimation {
            PauseAnimation { duration: 280 }
            NumberAnimation {
                target: authorText
                property: "opacity"
                from: 0.0
                to: 0.88
                duration: 950
                easing.type: Easing.InOutSine
            }
        }
    }

    ParallelAnimation {
        id: crawlAnim
        NumberAnimation {
            target: quoteText
            property: "opacity"
            from: 0.0
            to: 1.0
            duration: 520
            easing.type: Easing.OutSine
        }
        SequentialAnimation {
            PauseAnimation { duration: 240 }
            NumberAnimation {
                target: authorText
                property: "opacity"
                from: 0.0
                to: 0.90
                duration: 620
                easing.type: Easing.OutSine
            }
        }
        NumberAnimation {
            target: win
            property: "animOffsetY"
            from: 64.0
            to: 0.0
            duration: 1550
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: win
            property: "crawlTiltAngle"
            from: 36.0
            to: 14.0
            duration: 1550
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: win
            property: "crawlScale"
            from: 1.08
            to: 1.0
            duration: 1550
            easing.type: Easing.OutCubic
        }
    }

    Item {
        id: canvas
        anchors.fill: parent

        Rectangle {
            id: quoteCard
            readonly property real pad: 20
            readonly property string cStyle: win.store.containerStyle
            readonly property bool hasAccentBar: cStyle === "accent-bar"
            readonly property real accentExtraWidth: hasAccentBar ? 18 : 0
            readonly property real textColumnWidth: Math.max(
                180,
                Math.min(
                    Math.max(200, win.store.maxWidth - 48 - accentExtraWidth),
                    Math.ceil(Math.max(quoteMetrics.advanceWidth, authorMetrics.advanceWidth)) + 24
                )
            )
            readonly property real innerWidth: textColumnWidth + accentExtraWidth
            readonly property real maxX: Math.max(0, canvas.width - width - pad * 2)
            readonly property real maxY: Math.max(0, canvas.height - height - pad * 2)

            x: win.isDragging ? win.dragX : Math.round(win.store.posX * maxX) + pad
            y: win.isDragging ? win.dragY : Math.round(win.store.posY * maxY) + pad
            width: innerWidth + 48
            height: contentCol.implicitHeight + 36
            radius: (cStyle === "glass" || cStyle === "frame") ? win.store.cornerRadius : 10

            readonly property color bgBase: win.store.effectiveBgBaseColor
            readonly property color borderBase: win.store.effectiveBorderBaseColor
            readonly property color accentBase: win.store.effectiveAccentColor

            // Pure transparent interior for "none", "accent-bar", and "frame" (never pops a dark box on hover)
            color: cStyle === "glass"
                ? Qt.rgba(bgBase.r, bgBase.g, bgBase.b, Math.max(0.0, Math.min(1.0, win.store.bgOpacity)))
                : "transparent"

            border.width: {
                if (win.isDragging) return 1
                if ((cStyle === "glass" || cStyle === "frame") && win.store.showBorder) return 1
                return 0
            }

            border.color: {
                if (win.isDragging)
                    return Qt.rgba(accentBase.r, accentBase.g, accentBase.b, 0.65)
                const baseAlpha = cStyle === "frame"
                    ? (hoverHandler.hovered ? 0.62 : 0.42)
                    : (hoverHandler.hovered ? (win.store.followOmarchyTheme ? 0.55 : 0.34) : (win.store.followOmarchyTheme ? 0.36 : 0.18))
                return Qt.rgba(borderBase.r, borderBase.g, borderBase.b, baseAlpha)
            }

            Behavior on color { ColorAnimation { duration: 150 } }

            onXChanged: cardMask.changed()
            onYChanged: cardMask.changed()
            onWidthChanged: cardMask.changed()
            onHeightChanged: cardMask.changed()

            HoverHandler { id: hoverHandler }

            MouseArea {
                id: cardMouse
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: win.isDragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor

                property point pressOrigin: Qt.point(0, 0)
                property real startX: 0
                property real startY: 0
                property bool dragged: false

                onPressed: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        win.editorRequested()
                        return
                    }
                    pressOrigin = mapToItem(canvas, mouse.x, mouse.y)
                    startX = quoteCard.x
                    startY = quoteCard.y
                    dragged = false
                }

                onPositionChanged: mouse => {
                    if (!(mouse.buttons & Qt.LeftButton) || win.store.locked) return
                    const cur = mapToItem(canvas, mouse.x, mouse.y)
                    const dx = cur.x - pressOrigin.x
                    const dy = cur.y - pressOrigin.y

                    if (!dragged && Math.hypot(dx, dy) > 6) {
                        dragged = true
                        win.isDragging = true
                    }
                    if (dragged) {
                        const pad = quoteCard.pad
                        win.dragX = Math.max(pad, Math.min(startX + dx, canvas.width - quoteCard.width - pad))
                        win.dragY = Math.max(pad, Math.min(startY + dy, canvas.height - quoteCard.height - pad))
                    }
                }

                onReleased: mouse => {
                    if (mouse.button !== Qt.LeftButton) return
                    if (dragged) {
                        const maxX = Math.max(1, quoteCard.maxX)
                        const maxY = Math.max(1, quoteCard.maxY)
                        win.store.posX = Math.max(0, Math.min(1, (win.dragX - quoteCard.pad) / maxX))
                        win.store.posY = Math.max(0, Math.min(1, (win.dragY - quoteCard.pad) / maxY))
                        win.isDragging = false
                        dragged = false
                        cardMask.changed()
                    } else {
                        win.store.nextQuote()
                    }
                }
            }

            Item {
                id: stageWrapper
                anchors.centerIn: parent
                width: quoteCard.innerWidth
                height: contentCol.implicitHeight

                transform: [
                    Scale {
                        origin.x: stageWrapper.width * 0.5
                        origin.y: stageWrapper.height * 0.5
                        xScale: win.crawlScale
                        yScale: win.crawlScale
                    },
                    Rotation {
                        origin.x: stageWrapper.width * 0.5
                        origin.y: stageWrapper.height * 0.5
                        axis { x: 1; y: 0; z: 0 }
                        angle: win.crawlTiltAngle
                    },
                    Translate {
                        y: win.animOffsetY
                    }
                ]

                Rectangle {
                    id: accentBarRect
                    visible: quoteCard.hasAccentBar
                    x: win.store.accentBarSide === "right" ? (quoteCard.innerWidth - width) : 0
                    y: 0
                    width: 4
                    height: contentCol.implicitHeight
                    radius: 2
                    color: quoteCard.accentBase
                    opacity: quoteText.opacity
                }

                Column {
                    id: contentCol
                    x: (quoteCard.hasAccentBar && win.store.accentBarSide !== "right") ? 18 : 0
                    y: 0
                    width: quoteCard.textColumnWidth
                    spacing: 8

                    readonly property int alignmentFlag: win.store.textAlign === "left"
                        ? Text.AlignLeft
                        : (win.store.textAlign === "right" ? Text.AlignRight : Text.AlignHCenter)

                    readonly property bool useShadowLayer: win.store.textEffect === "soft-shadow" || win.store.textEffect === "cinema-outline"
                    readonly property bool useCinemaOutline: win.store.textEffect === "cinema-outline"

                    // Reserves final wrapped height so typewriter/crawl modes never jump vertically
                    Item {
                        width: parent.width
                        height: Math.max(1, ghostQuote.implicitHeight)

                        Text {
                            id: ghostQuote
                            width: parent.width
                            visible: false
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                            horizontalAlignment: contentCol.alignmentFlag
                            font.family: win.store.fontFamily
                            font.pixelSize: win.store.fontSize
                            font.weight: win.store.effectiveFontWeightEnum
                            font.italic: win.store.italic
                            font.letterSpacing: win.store.letterSpacing
                            text: win.displayFullText
                        }

                        Text {
                            id: quoteText
                            anchors.fill: parent
                            wrapMode: Text.WordWrap
                            textFormat: Text.PlainText
                            horizontalAlignment: contentCol.alignmentFlag
                            font.family: win.store.fontFamily
                            font.pixelSize: win.store.fontSize
                            font.weight: win.store.effectiveFontWeightEnum
                            font.italic: win.store.italic
                            font.letterSpacing: win.store.letterSpacing
                            color: win.store.effectiveTextColor
                            style: contentCol.useCinemaOutline ? Text.Outline : Text.Normal
                            styleColor: contentCol.useCinemaOutline ? "#eb000000" : "transparent"
                            text: win.store.animationMode === "typewriter"
                                ? win.displayFullText.slice(0, win.charIndex) + (win.isTyping ? "▎" : "")
                                : win.displayFullText

                            layer.enabled: contentCol.useShadowLayer
                            layer.smooth: true
                            layer.effect: MultiEffect {
                                shadowEnabled: true
                                shadowColor: contentCol.useCinemaOutline ? "#e0000000" : "#c8000000"
                                shadowBlur: contentCol.useCinemaOutline ? 0.35 : 0.55
                                shadowVerticalOffset: 2
                                shadowHorizontalOffset: contentCol.useCinemaOutline ? 1 : 0
                            }
                        }
                    }

                    Text {
                        id: authorText
                        visible: win.displayFullAuthor.length > 0
                        width: parent.width
                        wrapMode: Text.WordWrap
                        textFormat: Text.PlainText
                        horizontalAlignment: contentCol.alignmentFlag
                        font.family: win.store.fontFamily
                        font.pixelSize: win.authorPixelSize
                        font.weight: win.authorWeightEnum
                        font.italic: win.authorIsItalic
                        font.letterSpacing: win.authorLetterSpacing
                        color: win.store.effectiveAuthorColor
                        style: contentCol.useCinemaOutline ? Text.Outline : Text.Normal
                        styleColor: contentCol.useCinemaOutline ? "#e6000000" : "transparent"
                        text: "— " + win.displayFullAuthor

                        layer.enabled: contentCol.useShadowLayer && win.displayFullAuthor.length > 0
                        layer.smooth: true
                        layer.effect: MultiEffect {
                            shadowEnabled: true
                            shadowColor: contentCol.useCinemaOutline ? "#d9000000" : "#bf000000"
                            shadowBlur: contentCol.useCinemaOutline ? 0.32 : 0.50
                            shadowVerticalOffset: 2
                            shadowHorizontalOffset: contentCol.useCinemaOutline ? 1 : 0
                        }
                    }
                }
            }

            // Subtle corner gear button (fades in on hover without any box popping up around the quote)
            Rectangle {
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 6
                width: 24
                height: 24
                radius: 6
                color: gearMouse.containsMouse ? "#6611111b" : "#3811111b"
                border.width: 1
                border.color: gearMouse.containsMouse ? "#55ffffff" : "#22ffffff"
                opacity: (hoverHandler.hovered && !win.isDragging) ? 1.0 : 0.0
                visible: opacity > 0.01
                Behavior on opacity { NumberAnimation { duration: 140 } }

                Text {
                    anchors.centerIn: parent
                    text: "⚙"
                    textFormat: Text.PlainText
                    color: "#f4f4f5"
                    font.pixelSize: 13
                }

                MouseArea {
                    id: gearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: win.editorRequested()
                }
            }
        }
    }
}
// qmllint enable uncreatable-type
