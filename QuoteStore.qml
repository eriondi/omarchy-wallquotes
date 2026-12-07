pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
// qmllint disable import
import qs.Commons as Commons
// qmllint enable import

Item {
    id: root

    property alias quotes: data.quotes
    property alias currentIndex: data.currentIndex
    property alias posX: data.posX
    property alias posY: data.posY
    property alias locked: data.locked

    // Presets & Omarchy theme sync
    property alias themePreset: data.themePreset              // "omarchy" | "cinema" | "star-wars" | "minimal" | "custom"
    property alias followOmarchyTheme: data.followOmarchyTheme

    // Container, border & legibility effects
    property alias containerStyle: data.containerStyle        // "none" | "glass" | "accent-bar" | "frame"
    property alias accentBarSide: data.accentBarSide          // "left" | "right"
    property alias showBorder: data.showBorder
    property alias bgOpacity: data.bgOpacity                  // 0.0 .. 1.0
    property alias cornerRadius: data.cornerRadius            // 0 .. 32 px
    property alias textEffect: data.textEffect                // "none" | "soft-shadow" | "cinema-outline"

    // Colors (manual values; overridden live when followOmarchyTheme is true)
    property alias textColor: data.textColor
    property alias authorColor: data.authorColor
    property alias accentColor: data.accentColor
    property alias bgColor: data.bgColor
    property alias borderColor: data.borderColor

    // Typography & layout
    property alias fontFamily: data.fontFamily
    property alias fontSize: data.fontSize
    property alias fontWeight: data.fontWeight                // "light" | "normal" | "medium" | "bold"
    property alias uppercase: data.uppercase
    property alias italic: data.italic
    property alias letterSpacing: data.letterSpacing          // -1.0 .. 6.0 px
    property alias maxWidth: data.maxWidth
    property alias textAlign: data.textAlign                  // "left" | "center" | "right"

    // Motion & rotation
    property alias animationMode: data.animationMode          // "typewriter" | "fade" | "cinema-fade" | "star-wars-crawl" | "instant"
    property alias typeSpeed: data.typeSpeed                  // ms per character
    property alias autoRotateMin: data.autoRotateMin          // 0 = off

    // Live Omarchy Quattro theme bindings with safe hex fallbacks
    // qmllint disable unresolved-type missing-property
    readonly property color omarchyTextColor: (Commons.Color && Commons.Color.foreground)
        ? Commons.Color.foreground
        : "#f5f5f4"
    readonly property color omarchyMutedColor: {
        if (Commons.Color && Commons.Color.muted) {
            const m = Commons.Color.muted
            const fg = omarchyTextColor
            if (Qt.colorEqual(m, fg))
                return Qt.rgba(fg.r, fg.g, fg.b, 0.72)
            return m
        }
        return "#a6adc8"
    }
    readonly property color omarchyAccentColor: (Commons.Color && Commons.Color.accent)
        ? Commons.Color.accent
        : "#fab387"
    readonly property color omarchyBgBaseColor: (Commons.Color && Commons.Color.popups && Commons.Color.popups.background)
        ? Commons.Color.popups.background
        : ((Commons.Color && Commons.Color.background) ? Commons.Color.background : "#11111b")
    readonly property color omarchyBorderBaseColor: (Commons.Color && Commons.Color.popups && Commons.Color.popups.border)
        ? Commons.Color.popups.border
        : omarchyAccentColor
    readonly property string omarchyFontFamily: (Commons.Style && Commons.Style.font && Commons.Style.font.resolvedFamily)
        ? String(Commons.Style.font.resolvedFamily)
        : "Sans"
    readonly property int omarchyCornerRadius: (Commons.Style && Commons.Style.cornerRadius !== undefined && Commons.Style.cornerRadius >= 0)
        ? Math.min(32, Commons.Style.cornerRadius)
        : 12
    // qmllint enable unresolved-type missing-property

    readonly property color manualTextColor: (textColor && /^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(textColor)) ? textColor : "#f5f5f4"
    readonly property color manualAuthorColor: (authorColor && /^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(authorColor)) ? authorColor : "#a6adc8"
    readonly property color manualAccentColor: (accentColor && /^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(accentColor)) ? accentColor : "#fab387"
    readonly property color manualBgColor: (bgColor && /^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(bgColor)) ? bgColor : "#11111b"
    readonly property color manualBorderColor: (borderColor && /^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/.test(borderColor)) ? borderColor : "#ffffff"

    readonly property color effectiveTextColor: followOmarchyTheme ? omarchyTextColor : manualTextColor
    readonly property color effectiveAuthorColor: followOmarchyTheme ? omarchyMutedColor : manualAuthorColor
    readonly property color effectiveAccentColor: followOmarchyTheme ? omarchyAccentColor : manualAccentColor
    readonly property color effectiveBgBaseColor: followOmarchyTheme ? omarchyBgBaseColor : manualBgColor
    readonly property color effectiveBorderBaseColor: followOmarchyTheme ? omarchyBorderBaseColor : manualBorderColor

    readonly property int effectiveFontWeightEnum: {
        if (fontWeight === "light") return Font.Light
        if (fontWeight === "normal") return Font.Normal
        if (fontWeight === "bold") return Font.Bold
        return Font.Medium
    }

    readonly property var currentQuote: {
        if (!quotes || quotes.length === 0)
            return { text: "Right-click to add your first quote.", author: "WallQuotes" }
        const idx = Math.max(0, Math.min(currentIndex, quotes.length - 1))
        return quotes[idx] || { text: "", author: "" }
    }

    FileView {
        id: fileView
        path: Quickshell.env("HOME") + "/.config/omarchy/wallquotes.json"
        atomicWrites: true
        printErrors: false

        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                saveTimer.restart()
            else
                console.warn("WallQuotes: failed to read wallquotes.json:", FileViewError.toString(error))
        }

        onSaveFailed: error => {
            console.warn("WallQuotes: failed to write wallquotes.json:", FileViewError.toString(error))
        }

        onAdapterUpdated: saveTimer.restart()

        adapter: JsonAdapter {
            id: data

            property var quotes: [
                { text: "Simplicity is prerequisite for reliability.", author: "Edsger W. Dijkstra" },
                { text: "What I cannot create, I do not understand.", author: "Richard Feynman" },
                { text: "We suffer more often in imagination than in reality.", author: "Seneca" }
            ]
            property int currentIndex: 0
            property real posX: 0.5
            property real posY: 0.78
            property bool locked: false

            property string themePreset: "custom"
            property bool followOmarchyTheme: false

            property string containerStyle: "none"
            property string accentBarSide: "left"
            property bool showBorder: true
            property real bgOpacity: 0.58
            property int cornerRadius: 14
            property string textEffect: "soft-shadow"

            property string textColor: "#f5f5f4"
            property string authorColor: "#a6adc8"
            property string accentColor: "#fab387"
            property string bgColor: "#11111b"
            property string borderColor: "#ffffff"

            property string fontFamily: "Sans"
            property int fontSize: 26
            property string fontWeight: "medium"
            property bool uppercase: false
            property bool italic: false
            property real letterSpacing: 0.0
            property int maxWidth: 640
            property string textAlign: "center"

            property string animationMode: "typewriter"
            property int typeSpeed: 38
            property int autoRotateMin: 0
        }
    }

    Timer {
        id: saveTimer
        interval: 250
        repeat: false
        onTriggered: fileView.writeAdapter()
    }

    Timer {
        id: rotateTimer
        interval: Math.max(1, root.autoRotateMin) * 60000
        running: root.autoRotateMin > 0 && root.quotes && root.quotes.length > 1
        repeat: true
        onTriggered: root.nextQuote()
    }

    function markCustom() {
        if (themePreset !== "custom")
            themePreset = "custom"
    }

    function setManualColor(role, hex) {
        if (!/^#[0-9a-fA-F]{6}$/.test(hex)) return
        followOmarchyTheme = false
        if (role === "text") textColor = hex
        else if (role === "author") authorColor = hex
        else if (role === "accent") accentColor = hex
        else if (role === "bg") bgColor = hex
        markCustom()
    }

    function setFollowOmarchy(enabled) {
        followOmarchyTheme = enabled
        markCustom()
    }

    function applyPreset(presetId) {
        if (presetId === "omarchy") {
            followOmarchyTheme = true
            containerStyle = "glass"
            showBorder = true
            bgOpacity = 0.68
            cornerRadius = omarchyCornerRadius
            textEffect = "none"
            fontFamily = omarchyFontFamily
            fontWeight = "medium"
            uppercase = false
            italic = false
            letterSpacing = 0.0
            textAlign = "center"
            animationMode = "fade"
            themePreset = "omarchy"
        } else if (presetId === "cinema") {
            followOmarchyTheme = false
            containerStyle = "none"
            showBorder = false
            textColor = "#f7d547"
            authorColor = "#f2e6b6"
            accentColor = "#f7d547"
            fontFamily = "Serif"
            fontWeight = "medium"
            uppercase = false
            italic = true
            letterSpacing = 0.4
            textAlign = "center"
            textEffect = "cinema-outline"
            animationMode = "cinema-fade"
            themePreset = "cinema"
        } else if (presetId === "star-wars") {
            followOmarchyTheme = false
            containerStyle = "none"
            showBorder = false
            textColor = "#ffe81f"
            authorColor = "#d9c53b"
            accentColor = "#ffe81f"
            fontFamily = "Sans"
            fontWeight = "bold"
            uppercase = true
            italic = false
            letterSpacing = 2.5
            textAlign = "center"
            textEffect = "cinema-outline"
            animationMode = "star-wars-crawl"
            themePreset = "star-wars"
        } else if (presetId === "minimal") {
            followOmarchyTheme = false
            containerStyle = "none"
            showBorder = false
            textColor = "#f8fafc"
            authorColor = "#cbd5e1"
            accentColor = "#e2e8f0"
            fontFamily = "Sans"
            fontWeight = "normal"
            uppercase = false
            italic = false
            letterSpacing = 0.2
            textAlign = "center"
            textEffect = "soft-shadow"
            animationMode = "fade"
            themePreset = "minimal"
        }
    }

    function centerHorizontally() {
        posX = 0.5
    }

    function nextQuote() {
        if (!quotes || quotes.length <= 1) return
        currentIndex = (currentIndex + 1) % quotes.length
    }

    function prevQuote() {
        if (!quotes || quotes.length <= 1) return
        currentIndex = (currentIndex - 1 + quotes.length) % quotes.length
    }

    function selectQuote(index) {
        if (!quotes || quotes.length === 0) return
        currentIndex = Math.max(0, Math.min(index, quotes.length - 1))
    }

    function addQuote(text, author) {
        const cleanText = text.trim()
        if (cleanText.length === 0) return
        const copy = quotes ? quotes.slice() : []
        copy.push({ text: cleanText, author: (author || "").trim() })
        quotes = copy
        currentIndex = copy.length - 1
    }

    function updateQuote(index, text, author) {
        if (!quotes || index < 0 || index >= quotes.length) return
        const cleanText = text.trim()
        if (cleanText.length === 0) return
        const copy = quotes.slice()
        copy[index] = { text: cleanText, author: (author || "").trim() }
        quotes = copy
    }

    function removeQuote(index) {
        if (!quotes || index < 0 || index >= quotes.length) return
        const copy = quotes.slice()
        copy.splice(index, 1)
        quotes = copy
        if (currentIndex >= copy.length)
            currentIndex = Math.max(0, copy.length - 1)
    }
}
