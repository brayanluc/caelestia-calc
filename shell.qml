import QtQuick
import QtQuick.Layouts
import Quickshell

FloatingWindow {
    id: win

    title: "Caelestia Calc"
    color: "transparent"
    visible: true
    onVisibleChanged: if (!visible) Qt.quit()

    implicitWidth: 596
    implicitHeight: 628
    minimumSize: Qt.size(596, 628)
    maximumSize: Qt.size(596, 628)

    property bool copiedFlash: false
    property bool clearingHistory: false
    property bool _stickToEnd: true
    property string _prevExpr: ""
    property string _lastPreview: ""

    property bool _historyReady: false
    property int _prevHistoryCount: 0
    property var _lastTopHistory: null
    property bool _animateNewHistory: false

    readonly property int displayFontSize: {
        const avail = Math.max(1, exprFlick.width - 4)
        if (exprMeasure.implicitWidth <= avail) return 36
        return Math.max(27, Math.floor(36 * avail / exprMeasure.implicitWidth))
    }

    Text {
        id: exprMeasure
        visible: false
        font.family: Theme.fontSans
        font.pixelSize: 36
        font.weight: Font.Bold
        text: CalcEngine.expr
    }

    readonly property bool showLivePreview: CalcEngine.preview !== ""
        && !CalcEngine.hasError
        && CalcEngine.preview !== CalcEngine.expr
        && /[+−\-×÷%^!()√πe]|sin|cos|tan|ln|log/.test(CalcEngine.expr)

    Timer {
        id: copyTimer
        interval: 1000
        onTriggered: win.copiedFlash = false
    }

    Timer {
        id: startupHistoryTimer
        interval: 120
        running: true
        onTriggered: win._historyReady = true
    }

    Timer {
        id: historyAnimResetTimer
        interval: 80
        onTriggered: win._animateNewHistory = false
    }

    function triggerCopy() {
        CalcEngine.copyResult()
        win.copiedFlash = true
        copyTimer.restart()
    }

    ListModel {
        id: exprModel
    }

    Connections {
        target: CalcEngine
        function onExprChanged() {
            const cur = CalcEngine.expr
            const prev = win._prevExpr
            const op = CalcEngine.lastOp
            win._stickToEnd = true

            if (op === "append" && cur.startsWith(prev) && cur.length > prev.length) {
                const added = cur.slice(prev.length)
                for (let i = 0; i < added.length; i++) {
                    exprModel.append({ ch: added[i], animateIn: true })
                }
            } else if (op === "backspace" && prev.startsWith(cur) && prev.length > cur.length) {
                const removed = prev.slice(cur.length)
                ghostChar.text = removed
                ghostAnim.restart()
                while (exprModel.count > cur.length) {
                    exprModel.remove(exprModel.count - 1)
                }
                if (cur === "") {
                    zeroClearAnim.restart()
                }
            } else {
                const wasCommit = (op === "commit") || (
                    prev.length > 0
                    && cur.length > 0
                    && cur !== prev
                    && !cur.startsWith(prev)
                    && !prev.startsWith(cur)
                )

                if (wasCommit && prev !== "") {
                    commitOldExpr.text = prev
                    commitOutAnim.restart()
                }

                exprModel.clear()
                for (let i = 0; i < cur.length; i++) {
                    exprModel.append({ ch: cur[i], animateIn: false })
                }

                if (cur === "") {
                    zeroClearAnim.restart()
                } else if (wasCommit) {
                    commitRiseAnim.restart()
                } else {
                    displayPulse.restart()
                }
            }
            win._prevExpr = cur
        }

        function onButtonFlash(token) {
            if (token === "C") {
                zeroClearAnim.restart()
            }
        }

        function onPreviewChanged() {
            if (win.showLivePreview) {
                win._lastPreview = CalcEngine.preview
                previewPulse.restart()
            }
        }

        function onHistoryChanged() {
            const list = CalcEngine.history
            const top = list.length > 0 ? list[0] : null
            if (!win._historyReady) {
                win._prevHistoryCount = list.length
                win._lastTopHistory = top
                return
            }
            if (top !== null && top !== win._lastTopHistory && list.length >= win._prevHistoryCount) {
                win._animateNewHistory = true
                historyAnimResetTimer.restart()
            }
            win._prevHistoryCount = list.length
            win._lastTopHistory = top
        }
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 20
        color: Theme.alpha(Theme.surface, Theme.isHyprland ? 0.58 : 0.94)
        focus: true

        Component.onCompleted: frame.forceActiveFocus()

        Behavior on color { ColorAnimation { duration: 200 } }

        Keys.onPressed: (e) => {
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                CalcEngine.commit()
            } else if (e.key === Qt.Key_Backspace) {
                CalcEngine.backspace()
            } else if (e.key === Qt.Key_Escape) {
                CalcEngine.clear()
            } else if ((e.modifiers & Qt.ControlModifier) && (e.key === Qt.Key_Q || e.key === Qt.Key_W)) {
                Qt.quit()
            } else if ((e.modifiers & Qt.ControlModifier) && e.key === Qt.Key_C) {
                win.triggerCopy()
            } else if (e.text === "s") {
                CalcEngine.append("√(")
            } else if (e.text.length === 1 && "0123456789.,+-*/%^()!".indexOf(e.text) !== -1) {
                const map = { "*": "×", "/": "÷", "-": "−", ",": "." }
                CalcEngine.append(map[e.text] || e.text)
            } else {
                return
            }
            e.accepted = true
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.topMargin: 10
            anchors.bottomMargin: 14
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 8

            // Barra Superior Minimalista (arraste da janela + botão fechar discreto)
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 26

                MouseArea {
                    anchors.fill: parent
                    onPressed: win.startSystemMove()
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 2
                    spacing: 8

                    Text {
                        text: "Caelestia Calc"
                        color: Theme.alpha(Theme.fgSurfaceVariant, 0.78)
                        font.family: Theme.fontSans
                        font.pixelSize: 12
                        font.weight: Font.Medium
                        font.letterSpacing: 0.1
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        id: closeWinBtn
                        implicitWidth: 26
                        implicitHeight: 26
                        radius: closeWinMouse.pressed ? 8 : 13
                        color: closeWinMouse.pressed
                            ? Theme.alpha(Theme.error, 0.30)
                            : (closeWinMouse.containsMouse
                                ? Theme.alpha(Theme.error, 0.20)
                                : Theme.alpha(Theme.surfaceContainerHigh, 0.50))
                        border.width: 1
                        border.color: closeWinMouse.containsMouse
                            ? Theme.alpha(Theme.error, 0.28)
                            : Theme.alpha(Theme.fgSurface, 0.06)
                        scale: closeWinMouse.pressed ? 0.90 : (closeWinMouse.containsMouse ? 1.04 : 1.0)

                        Behavior on color { ColorAnimation { duration: 130 } }
                        Behavior on border.color { ColorAnimation { duration: 130 } }
                        Behavior on radius { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                        Behavior on scale { SpringAnimation { spring: 5.5; damping: 0.32 } }

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: closeWinMouse.containsMouse ? Theme.error : Theme.fgSurfaceVariant
                            font.family: Theme.fontSans
                            font.pixelSize: 11
                            font.weight: Font.Bold

                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        MouseArea {
                            id: closeWinMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Qt.quit()
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                // Coluna Principal: Visor + Científica + Teclado Numérico
                ColumnLayout {
                    id: calcColumn
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumWidth: 304
                    Layout.preferredWidth: 312
                    spacing: 10

                    // Card do Visor
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 124
                        radius: 20
                        color: Theme.alpha(Theme.surfaceContainerLow, Theme.isHyprland ? 0.56 : 0.72)
                        border.width: 1
                        border.color: Theme.alpha(Theme.fgSurface, 0.06)

                        MouseArea {
                            anchors.fill: parent
                            onPressed: win.startSystemMove()
                            onDoubleClicked: win.triggerCopy()
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 2

                            // Barra interna do visor
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                CalcButton {
                                    implicitWidth: 46
                                    implicitHeight: 26
                                    label: CalcEngine.degMode ? "DEG" : "RAD"
                                    fontSize: 11
                                    fontWeight: Font.DemiBold
                                    isPill: true
                                    bgColor: CalcEngine.degMode
                                        ? Theme.alpha(Theme.secondaryContainer, 0.68)
                                        : Theme.alpha(Theme.tertiaryContainer, 0.78)
                                    fgColor: CalcEngine.degMode
                                        ? Theme.fgSecondaryContainer
                                        : Theme.fgTertiaryContainer
                                    borderColor: CalcEngine.degMode
                                        ? Theme.alpha(Theme.fgSurface, 0.07)
                                        : Theme.alpha(Theme.tertiary, 0.35)
                                    trailColor: CalcEngine.degMode ? Theme.primary : Theme.tertiary
                                    onTriggered: CalcEngine.toggleAngle()
                                }

                                CalcButton {
                                    visible: CalcEngine.history.length > 0
                                    implicitWidth: 44
                                    implicitHeight: 26
                                    label: "ANS"
                                    fontSize: 11
                                    fontWeight: Font.DemiBold
                                    isPill: true
                                    bgColor: Theme.alpha(Theme.surfaceContainerHigh, 0.56)
                                    fgColor: Theme.fgSurface
                                    onTriggered: CalcEngine.append(CalcEngine.history[0].result)
                                }

                                Item { Layout.fillWidth: true }

                                CalcButton {
                                    implicitWidth: I18n.isPt
                                        ? (win.copiedFlash ? 84 : 78)
                                        : (win.copiedFlash ? 78 : 68)
                                    implicitHeight: 26
                                    label: win.copiedFlash ? ("✓ " + I18n.t("copied")) : ("⧉ " + I18n.t("copy"))
                                    fontSize: 11
                                    fontWeight: Font.DemiBold
                                    isPill: true
                                    bgColor: win.copiedFlash
                                        ? Theme.primaryContainer
                                        : Theme.alpha(Theme.secondaryContainer, 0.58)
                                    fgColor: win.copiedFlash
                                        ? Theme.fgPrimaryContainer
                                        : Theme.fgSecondaryContainer
                                    onTriggered: win.triggerCopy()
                                }
                            }

                            Item { Layout.fillHeight: true }

                            // Linha Principal: Expressão digitada + transição de subida ao confirmar
                            Item {
                                id: exprContainer
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44

                                readonly property bool hasLeftOverflow: exprRow.width > exprFlick.width && exprFlick.contentX > 2
                                readonly property bool hasRightOverflow: exprRow.width > exprFlick.width
                                    && exprFlick.contentX < (exprRow.width - exprFlick.width - 2)

                                Text {
                                    id: commitMeasure
                                    visible: false
                                    font.family: Theme.fontSans
                                    font.pixelSize: 36
                                    font.weight: Font.Bold
                                    text: commitOldExpr.text
                                }

                                // Expressão antiga subindo e sumindo ao apertar Enter
                                Text {
                                    id: commitOldExpr
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    horizontalAlignment: Text.AlignRight
                                    elide: Text.ElideLeft
                                    font.family: Theme.fontSans
                                    font.pixelSize: {
                                        const avail = Math.max(1, exprContainer.width - 4)
                                        if (commitMeasure.implicitWidth <= avail) return 36
                                        return Math.max(27, Math.floor(36 * avail / commitMeasure.implicitWidth))
                                    }
                                    font.weight: Font.Bold
                                    color: Theme.fgSurfaceVariant
                                    opacity: 0
                                    property real slideY: 0
                                    transform: Translate { y: commitOldExpr.slideY }

                                    ParallelAnimation {
                                        id: commitOutAnim
                                        NumberAnimation { target: commitOldExpr; property: "opacity"; from: 0.85; to: 0.0; duration: 190; easing.type: Easing.OutQuad }
                                        NumberAnimation { target: commitOldExpr; property: "slideY"; from: 0; to: -24; duration: 210; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: commitOldExpr; property: "scale"; from: 1.0; to: 0.90; duration: 210; easing.type: Easing.OutCubic }
                                    }
                                }

                                Text {
                                    id: zeroPlaceholder
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    transformOrigin: Item.Right
                                    text: "0"
                                    color: Theme.fgSurface
                                    font.family: Theme.fontSans
                                    font.pixelSize: 36
                                    font.weight: Font.Bold
                                    opacity: exprModel.count === 0 ? 1.0 : 0.0
                                    scale: exprModel.count === 0 ? 1.0 : 0.85

                                    property real slideY: 0
                                    transform: Translate { y: zeroPlaceholder.slideY }

                                    Behavior on opacity {
                                        enabled: !zeroClearAnim.running
                                        NumberAnimation { duration: 140 }
                                    }
                                    Behavior on scale {
                                        enabled: !zeroClearAnim.running
                                        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                                    }

                                    ParallelAnimation {
                                        id: zeroClearAnim
                                        NumberAnimation { target: zeroPlaceholder; property: "opacity"; from: 0.30; to: 1.0; duration: 150; easing.type: Easing.OutQuad }
                                        NumberAnimation { target: zeroPlaceholder; property: "scale"; from: 0.65; to: 1.0; duration: 240; easing.type: Easing.OutBack }
                                        NumberAnimation { target: zeroPlaceholder; property: "slideY"; from: -8; to: 0; duration: 200; easing.type: Easing.OutCubic }
                                    }
                                }

                                Text {
                                    id: ghostChar
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    font.family: Theme.fontSans
                                    font.pixelSize: win.displayFontSize
                                    font.weight: Font.Bold
                                    color: Theme.fgSurface
                                    opacity: 0
                                    property real slideY: 0
                                    transform: Translate { y: ghostChar.slideY }

                                    ParallelAnimation {
                                        id: ghostAnim
                                        NumberAnimation { target: ghostChar; property: "opacity"; from: 0.9; to: 0.0; duration: 140 }
                                        NumberAnimation { target: ghostChar; property: "scale"; from: 1.0; to: 0.45; duration: 140; easing.type: Easing.InCubic }
                                        NumberAnimation { target: ghostChar; property: "slideY"; from: 0; to: -10; duration: 140; easing.type: Easing.InCubic }
                                    }
                                }

                                Flickable {
                                    id: exprFlick
                                    anchors.fill: parent
                                    anchors.topMargin: -4
                                    anchors.bottomMargin: -4
                                    clip: !commitRiseAnim.running && exprRow.width > width
                                    interactive: exprRow.width > width
                                    boundsBehavior: Flickable.StopAtBounds
                                    contentWidth: Math.max(width, exprRow.width)
                                    contentHeight: height

                                    NumberAnimation {
                                        id: exprScrollAnim
                                        target: exprFlick
                                        property: "contentX"
                                        duration: 160
                                        easing.type: Easing.OutCubic
                                    }

                                    function panBy(delta) {
                                        win._stickToEnd = false
                                        const maxX = Math.max(0, exprRow.width - width)
                                        exprScrollAnim.to = Math.max(0, Math.min(maxX, contentX + delta))
                                        exprScrollAnim.restart()
                                    }

                                    onMovementStarted: win._stickToEnd = false
                                    onWidthChanged: {
                                        const maxX = Math.max(0, exprRow.width - width)
                                        if (win._stickToEnd) contentX = maxX
                                        else if (contentX > maxX) contentX = maxX
                                    }

                                    WheelHandler {
                                        enabled: exprRow.width > exprFlick.width
                                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                        onWheel: (event) => {
                                            win._stickToEnd = false
                                            const delta = event.angleDelta.x !== 0 ? event.angleDelta.x : event.angleDelta.y
                                            const maxX = Math.max(0, exprRow.width - exprFlick.width)
                                            exprFlick.contentX = Math.max(0, Math.min(maxX, exprFlick.contentX - delta * 0.6))
                                            event.accepted = true
                                        }
                                    }

                                    Row {
                                        id: exprRow
                                        height: parent.height
                                        x: Math.max(0, exprFlick.width - width)
                                        transformOrigin: Item.Right

                                        property real riseY: 0
                                        transform: Translate { y: exprRow.riseY }

                                        onWidthChanged: {
                                            const maxX = Math.max(0, width - exprFlick.width)
                                            if (win._stickToEnd) exprFlick.contentX = maxX
                                            else if (exprFlick.contentX > maxX) exprFlick.contentX = maxX
                                        }

                                        // Pulso padrão ao colar do histórico
                                        ParallelAnimation {
                                            id: displayPulse
                                            NumberAnimation { target: exprRow; property: "opacity"; from: 0.35; to: 1.0; duration: 170 }
                                            NumberAnimation { target: exprRow; property: "scale"; from: 0.93; to: 1.0; duration: 190; easing.type: Easing.OutBack }
                                        }

                                        // Subida contínua do resultado da linha inferior para o lugar da conta
                                        ParallelAnimation {
                                            id: commitRiseAnim
                                            NumberAnimation { target: exprRow; property: "riseY"; from: 28; to: 0; duration: 240; easing.type: Easing.OutCubic }
                                            NumberAnimation { target: exprRow; property: "scale"; from: 0.62; to: 1.0; duration: 240; easing.type: Easing.OutCubic }
                                            NumberAnimation { target: exprRow; property: "opacity"; from: 0.75; to: 1.0; duration: 160 }
                                        }

                                        Repeater {
                                            model: exprModel
                                            delegate: Text {
                                                id: charText
                                                height: exprRow.height
                                                verticalAlignment: Text.AlignVCenter
                                                text: model.ch
                                                color: CalcEngine.hasError ? Theme.error : Theme.fgSurface
                                                font.family: Theme.fontSans
                                                font.pixelSize: win.displayFontSize
                                                font.weight: Font.Bold

                                                property real slideY: 0
                                                transform: Translate { y: charText.slideY }

                                                Behavior on color { ColorAnimation { duration: 150 } }
                                                Behavior on font.pixelSize { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                                                Component.onCompleted: {
                                                    if (model.animateIn) {
                                                        popInAnim.start()
                                                    }
                                                }

                                                ParallelAnimation {
                                                    id: popInAnim
                                                    NumberAnimation {
                                                        target: charText
                                                        property: "opacity"
                                                        from: 0.0
                                                        to: 1.0
                                                        duration: 140
                                                    }
                                                    NumberAnimation {
                                                        target: charText
                                                        property: "scale"
                                                        from: 0.45
                                                        to: 1.0
                                                        duration: 180
                                                        easing.type: Easing.OutBack
                                                    }
                                                    NumberAnimation {
                                                        target: charText
                                                        property: "slideY"
                                                        from: 10
                                                        to: 0
                                                        duration: 160
                                                        easing.type: Easing.OutCubic
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                Repeater {
                                    model: [
                                        { isLeft: true,  glyph: "‹", delta: -120 },
                                        { isLeft: false, glyph: "›", delta: 120 }
                                    ]
                                    delegate: Rectangle {
                                        anchors.left: modelData.isLeft ? parent.left : undefined
                                        anchors.right: modelData.isLeft ? undefined : parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 22
                                        height: 26
                                        radius: 13
                                        visible: opacity > 0.01
                                        opacity: (modelData.isLeft ? exprContainer.hasLeftOverflow : exprContainer.hasRightOverflow) ? 1.0 : 0.0
                                        color: panMouse.containsMouse
                                            ? Theme.alpha(Theme.secondaryContainer, 0.92)
                                            : Theme.alpha(Theme.surfaceContainerHighest, 0.86)
                                        border.width: 1
                                        border.color: Theme.alpha(Theme.fgSurface, 0.10)

                                        Behavior on opacity { NumberAnimation { duration: 120 } }
                                        Behavior on color { ColorAnimation { duration: 110 } }

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.glyph
                                            color: Theme.fgSurface
                                            font.family: Theme.fontSans
                                            font.pixelSize: 15
                                            font.weight: Font.Bold
                                        }

                                        MouseArea {
                                            id: panMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: exprFlick.panBy(modelData.delta)
                                        }
                                    }
                                }
                            }

                            // Linha Secundária: Prévia discreta abaixo da expressão
                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 24

                                Text {
                                    id: previewText
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    horizontalAlignment: Text.AlignRight
                                    elide: Text.ElideLeft
                                    text: win.showLivePreview ? ("= " + CalcEngine.preview) : ""
                                    color: Theme.primary
                                    font.family: Theme.fontSans
                                    font.pixelSize: 19
                                    font.weight: Font.DemiBold
                                    opacity: win.showLivePreview ? 1.0 : 0.0
                                    transformOrigin: Item.Right

                                    ParallelAnimation {
                                        id: previewPulse
                                        NumberAnimation { target: previewText; property: "scale"; from: 0.96; to: 1.0; duration: 140; easing.type: Easing.OutCubic }
                                    }
                                }
                            }
                        }
                    }

                    // Funções Científicas (camada secundária calma, sem moldura externa)
                    GridLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 110
                        columns: 4
                        rowSpacing: 6
                        columnSpacing: 6

                        Repeater {
                            model: [
                                { l: "sin", v: "sin(" }, { l: "cos", v: "cos(" }, { l: "tan", v: "tan(" }, { l: "√", v: "√(" },
                                { l: "ln", v: "ln(" },   { l: "log", v: "log(" }, { l: "xʸ", v: "^" },     { l: "x!", v: "!" },
                                { l: "(", v: "(" },      { l: ")", v: ")" },      { l: "π", v: "π" },      { l: "e", v: "e" }
                            ]
                            delegate: CalcButton {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                label: modelData.l
                                flashToken: modelData.v
                                fontSize: 13
                                isPill: false
                                baseRadius: 12
                                bgColor: Theme.alpha(Theme.surfaceContainer, 0.58)
                                fgColor: Theme.fgSurfaceVariant
                                borderColor: Theme.alpha(Theme.fgSurface, 0.05)
                                onTriggered: CalcEngine.append(modelData.v)
                            }
                        }
                    }

                    // Teclado Principal
                    GridLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 280
                        columns: 4
                        rowSpacing: 8
                        columnSpacing: 8

                        Repeater {
                            model: [
                                { l: "C", v: "C", t: "act" }, { l: "⌫", v: "⌫", t: "act" }, { l: "%", v: "%", t: "act" }, { l: "÷", v: "÷", t: "op" },
                                { l: "7", v: "7", t: "dig" }, { l: "8", v: "8", t: "dig" }, { l: "9", v: "9", t: "dig" }, { l: "×", v: "×", t: "op" },
                                { l: "4", v: "4", t: "dig" }, { l: "5", v: "5", t: "dig" }, { l: "6", v: "6", t: "dig" }, { l: "−", v: "−", t: "op" },
                                { l: "1", v: "1", t: "dig" }, { l: "2", v: "2", t: "dig" }, { l: "3", v: "3", t: "dig" }, { l: "+", v: "+", t: "op" },
                                { l: "0", v: "0", t: "dig", span: 2 }, { l: ".", v: ".", t: "dig" }, { l: "=", v: "=", t: "eq" }
                            ]
                            delegate: CalcButton {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.columnSpan: modelData.span || 1
                                label: modelData.l
                                flashToken: modelData.v
                                fontFamily: modelData.v === "⌫" ? Theme.fontMono : Theme.fontSans
                                fontSize: modelData.t === "op" || modelData.t === "eq" ? 22 : 18
                                fontWeight: modelData.t === "eq" ? Font.Bold : Font.Medium
                                isPill: modelData.t === "dig" || modelData.t === "act"
                                baseRadius: 20
                                bgColor: modelData.l === "C" ? Theme.alpha(Theme.tertiaryContainer, 0.78)
                                       : modelData.t === "act" ? Theme.alpha(Theme.secondaryContainer, 0.52)
                                       : modelData.t === "op"  ? Theme.alpha(Theme.secondaryContainer, 0.74)
                                       : modelData.t === "eq"  ? Theme.primary
                                       : Theme.alpha(Theme.surfaceContainerHighest, 0.60)
                                borderColor: modelData.l === "C" ? Theme.alpha(Theme.tertiary, 0.28)
                                           : modelData.t === "eq" ? "transparent"
                                           : modelData.t === "op" ? Theme.alpha(Theme.fgSurface, 0.08)
                                           : Theme.alpha(Theme.fgSurface, 0.07)
                                fgColor: modelData.l === "C" ? Theme.fgTertiaryContainer
                                       : modelData.t === "act" ? Theme.fgSecondaryContainer
                                       : modelData.t === "op"  ? Theme.fgSecondaryContainer
                                       : modelData.t === "eq"  ? Theme.fgPrimary
                                       : Theme.fgSurface
                                trailColor: modelData.l === "C" ? Theme.tertiary
                                          : modelData.t === "eq" ? Theme.fgPrimary
                                          : Theme.primary
                                onTriggered: {
                                    if (modelData.v === "C") CalcEngine.clear()
                                    else if (modelData.v === "⌫") CalcEngine.backspace()
                                    else if (modelData.v === "=") CalcEngine.commit()
                                    else CalcEngine.append(modelData.v)
                                }
                            }
                        }
                    }
                }

                // Painel de Apoio: Histórico em Lista Segmentada M3E
                Rectangle {
                    id: historyPane
                    property bool settingsOpen: false

                    Layout.fillHeight: true
                    Layout.minimumWidth: 220
                    Layout.preferredWidth: 232
                    radius: 20
                    color: Theme.alpha(Theme.surfaceContainerLow, Theme.isHyprland ? 0.56 : 0.72)
                    border.width: 1
                    border.color: Theme.alpha(Theme.fgSurface, 0.06)

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 5

                            Text {
                                text: I18n.t("history")
                                color: Theme.fgSurface
                                font.family: Theme.fontSans
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                font.letterSpacing: -0.2
                            }

                            Rectangle {
                                visible: CalcEngine.history.length > 0
                                implicitWidth: countTxt.implicitWidth + 10
                                implicitHeight: 22
                                radius: 11
                                color: Theme.alpha(Theme.secondaryContainer, 0.70)

                                Text {
                                    id: countTxt
                                    anchors.centerIn: parent
                                    text: CalcEngine.history.length
                                    color: Theme.fgSecondaryContainer
                                    font.family: Theme.fontMono
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                            }

                            CalcButton {
                                implicitWidth: 28
                                implicitHeight: 28
                                label: Theme.hasNerdFont ? "\uf013" : "⚙"
                                fontFamily: Theme.hasNerdFont ? Theme.fontMono : Theme.fontSans
                                fontSize: 13
                                isPill: true
                                rotation: historyPane.settingsOpen ? 60 : 0
                                bgColor: historyPane.settingsOpen
                                    ? Theme.alpha(Theme.primary, 0.24)
                                    : Theme.alpha(Theme.surfaceContainerHighest, 0.58)
                                fgColor: historyPane.settingsOpen ? Theme.primary : Theme.fgSurfaceVariant
                                trailColor: Theme.primary
                                borderColor: historyPane.settingsOpen
                                    ? Theme.alpha(Theme.primary, 0.34)
                                    : Theme.alpha(Theme.fgSurface, 0.08)
                                onTriggered: historyPane.settingsOpen = !historyPane.settingsOpen

                                Behavior on rotation {
                                    NumberAnimation { duration: 240; easing.type: Easing.OutBack }
                                }
                            }

                            Item { Layout.fillWidth: true }

                            CalcButton {
                                visible: CalcEngine.history.length > 0
                                implicitWidth: 58
                                implicitHeight: 28
                                label: I18n.t("clear")
                                fontSize: 11
                                fontWeight: Font.DemiBold
                                isPill: true
                                bgColor: Theme.alpha(Theme.error, 0.18)
                                fgColor: Theme.error
                                trailColor: Theme.error
                                borderColor: Theme.alpha(Theme.error, 0.22)
                                onTriggered: {
                                    if (!win.clearingHistory && CalcEngine.history.length > 0) {
                                        win.clearingHistory = true
                                        historyClearAnim.restart()
                                    }
                                }
                            }
                        }

                        // Gaveta expansível com Slider M3E (limite 1..100)
                        Item {
                            id: settingsDrawer
                            Layout.fillWidth: true
                            Layout.preferredHeight: historyPane.settingsOpen ? 66 : 0
                            clip: true
                            opacity: historyPane.settingsOpen ? 1.0 : 0.0
                            visible: Layout.preferredHeight > 0.5

                            Behavior on Layout.preferredHeight {
                                NumberAnimation { duration: 220; easing.type: Easing.OutCubic }
                            }
                            Behavior on opacity {
                                NumberAnimation { duration: 170; easing.type: Easing.OutQuad }
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                height: 62
                                radius: 14
                                color: Theme.alpha(Theme.surfaceContainerHigh, 0.60)
                                border.width: 1
                                border.color: Theme.alpha(Theme.primary, 0.18)

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    anchors.topMargin: 7
                                    anchors.bottomMargin: 7
                                    spacing: 4

                                    RowLayout {
                                        Layout.fillWidth: true

                                        Text {
                                            text: I18n.t("historyLimit")
                                            color: Theme.fgSurfaceVariant
                                            font.family: Theme.fontSans
                                            font.pixelSize: 11
                                            font.weight: Font.Medium
                                        }

                                        Item { Layout.fillWidth: true }

                                        Rectangle {
                                            implicitWidth: limitBadgeTxt.implicitWidth + 12
                                            implicitHeight: 19
                                            radius: 9.5
                                            scale: sliderMouse.pressed ? 1.08 : 1.0
                                            color: sliderMouse.pressed
                                                ? Theme.primary
                                                : Theme.alpha(Theme.primaryContainer, 0.58)

                                            Behavior on scale {
                                                SpringAnimation { spring: 5.5; damping: 0.32 }
                                            }
                                            Behavior on color {
                                                ColorAnimation { duration: 130 }
                                            }

                                            Text {
                                                id: limitBadgeTxt
                                                anchors.centerIn: parent
                                                text: Math.round(limitSlider.draftValue)
                                                color: sliderMouse.pressed ? Theme.fgPrimary : Theme.fgPrimaryContainer
                                                font.family: Theme.fontMono
                                                font.pixelSize: 11
                                                font.weight: Font.Bold
                                            }
                                        }
                                    }

                                    // Slider Dinâmico Material 3 Expressive (M3E)
                                    Item {
                                        id: limitSlider
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 24

                                        property real draftValue: CalcEngine.historyLimit
                                        readonly property real ratio: Math.max(0, Math.min(1, (draftValue - 1) / 99.0))
                                        readonly property real handleW: sliderMouse.pressed ? 3 : 4
                                        readonly property real handleH: sliderMouse.pressed ? 22 : 18
                                        readonly property real gap: 4
                                        readonly property real handleX: (handleW / 2) + ratio * Math.max(0, width - handleW)

                                        function updateFromX(mx) {
                                            const usable = Math.max(1, limitSlider.width - limitSlider.handleW)
                                            const norm = Math.max(0, Math.min(1, (mx - limitSlider.handleW / 2) / usable))
                                            limitSlider.draftValue = Math.round(1 + norm * 99)
                                        }

                                        Connections {
                                            target: CalcEngine
                                            function onHistoryLimitChanged() {
                                                if (!sliderMouse.pressed) limitSlider.draftValue = CalcEngine.historyLimit
                                            }
                                        }

                                        // Trilha ativa (esquerda)
                                        Rectangle {
                                            anchors.left: parent.left
                                            anchors.verticalCenter: parent.verticalCenter
                                            height: 10
                                            radius: 5
                                            width: Math.max(0, limitSlider.handleX - limitSlider.handleW / 2 - limitSlider.gap)
                                            visible: width > 1
                                            color: Theme.primary
                                        }

                                        // Trilha inativa (direita) com ponto indicador M3E
                                        Rectangle {
                                            id: inactiveTrack
                                            x: limitSlider.handleX + limitSlider.handleW / 2 + limitSlider.gap
                                            anchors.verticalCenter: parent.verticalCenter
                                            height: 10
                                            radius: 5
                                            width: Math.max(0, limitSlider.width - x)
                                            visible: width > 1
                                            color: Theme.alpha(Theme.secondaryContainer, 0.72)

                                            Rectangle {
                                                anchors.right: parent.right
                                                anchors.rightMargin: 3
                                                anchors.verticalCenter: parent.verticalCenter
                                                width: 4
                                                height: 4
                                                radius: 2
                                                color: Theme.primary
                                                visible: inactiveTrack.width > 12
                                            }
                                        }

                                        // Pino vertical M3E
                                        Rectangle {
                                            x: limitSlider.handleX - width / 2
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: limitSlider.handleW
                                            height: limitSlider.handleH
                                            radius: width / 2
                                            color: Theme.primary

                                            Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                                            Behavior on height { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                        }

                                        MouseArea {
                                            id: sliderMouse
                                            anchors.fill: parent
                                            anchors.topMargin: -4
                                            anchors.bottomMargin: -4
                                            hoverEnabled: true
                                            preventStealing: true
                                            cursorShape: Qt.PointingHandCursor
                                            onPressed: (mouse) => limitSlider.updateFromX(mouse.x)
                                            onPositionChanged: (mouse) => {
                                                if (pressed) limitSlider.updateFromX(mouse.x)
                                            }
                                            onReleased: CalcEngine.setHistoryLimit(limitSlider.draftValue)
                                        }

                                        WheelHandler {
                                            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                                            onWheel: (event) => {
                                                const step = (event.modifiers & Qt.ShiftModifier) ? 5 : 1
                                                const delta = event.angleDelta.y > 0 ? step : -step
                                                const next = Math.max(1, Math.min(100, Math.round(limitSlider.draftValue) + delta))
                                                limitSlider.draftValue = next
                                                CalcEngine.setHistoryLimit(next)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            clip: true

                            HoverHandler { id: historyAreaHover }

                            Column {
                                anchors.centerIn: parent
                                spacing: 3
                                opacity: (CalcEngine.history.length === 0 && !win.clearingHistory) ? 1.0 : 0.0
                                scale: opacity > 0.5 ? 1.0 : 0.94

                                Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutQuad } }
                                Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: I18n.t("emptyTitle")
                                    color: Theme.fgSurfaceVariant
                                    font.family: Theme.fontSans
                                    font.pixelSize: 13
                                    font.weight: Font.Medium
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: I18n.t("emptyHint")
                                    color: Theme.alpha(Theme.fgSurfaceVariant, 0.72)
                                    font.family: Theme.fontSans
                                    font.pixelSize: 11
                                }
                            }

                            ListView {
                                id: historyList
                                anchors.fill: parent
                                visible: CalcEngine.history.length > 0 || win.clearingHistory
                                spacing: 0
                                clip: true
                                model: CalcEngine.history

                                SequentialAnimation {
                                    id: historyClearAnim
                                    PauseAnimation { duration: Math.min(260, 165 + Math.min(CalcEngine.history.length, 7) * 14) }
                                    ScriptAction {
                                        script: {
                                            CalcEngine.clearHistory()
                                            win.clearingHistory = false
                                        }
                                    }
                                }

                                property bool animateNext: win._animateNewHistory

                                delegate: Item {
                                    id: histWrap
                                    width: ListView.view.width
                                    height: 56
                                    clip: true
                                    property bool removing: false

                                    function tryEnter() {
                                        if (historyList.animateNext && index === 0 && !itemEnterAnim.running) {
                                            itemEnterAnim.start()
                                        }
                                    }

                                    Component.onCompleted: {
                                        if (win.clearingHistory) {
                                            removing = true
                                            height = 0
                                            itemCard.opacity = 0.0
                                            return
                                        }
                                        Qt.callLater(tryEnter)
                                    }

                                    Connections {
                                        target: historyList
                                        function onAnimateNextChanged() {
                                            histWrap.tryEnter()
                                        }
                                    }

                                    Connections {
                                        target: win
                                        function onClearingHistoryChanged() {
                                            if (win.clearingHistory && !histWrap.removing) {
                                                histWrap.removing = true
                                                if (index <= 0) bulkExitAnim.start()
                                                else clearDelayTimer.start()
                                            }
                                        }
                                    }

                                    Timer {
                                        id: clearDelayTimer
                                        interval: Math.min(Math.max(0, index), 7) * 14
                                        onTriggered: bulkExitAnim.start()
                                    }

                                    ParallelAnimation {
                                        id: bulkExitAnim
                                        NumberAnimation { target: histWrap; property: "height"; to: 0; duration: 165; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: itemCard; property: "slideY"; from: 0; to: -20; duration: 165; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: itemCard; property: "scale"; from: 1.0; to: 0.90; duration: 165; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: itemCard; property: "opacity"; to: 0.0; duration: 130; easing.type: Easing.OutQuad }
                                    }

                                    ParallelAnimation {
                                        id: itemEnterAnim
                                        NumberAnimation { target: histWrap; property: "height"; from: 0; to: 56; duration: 280; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: itemCard; property: "opacity"; from: 0.0; to: 1.0; duration: 220; easing.type: Easing.OutQuad }
                                        NumberAnimation { target: itemCard; property: "slideY"; from: -20; to: 0; duration: 280; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: itemCard; property: "scale"; from: 0.90; to: 1.0; duration: 280; easing.type: Easing.OutCubic }
                                    }

                                    ParallelAnimation {
                                        id: removeItemAnim
                                        onFinished: CalcEngine.removeHistoryItem(index)
                                        NumberAnimation { target: histWrap; property: "height"; to: 0; duration: 180; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: itemCard; property: "slideY"; from: 0; to: -20; duration: 180; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: itemCard; property: "scale"; from: 1.0; to: 0.90; duration: 180; easing.type: Easing.OutCubic }
                                        NumberAnimation { target: itemCard; property: "opacity"; to: 0.0; duration: 140; easing.type: Easing.OutQuad }
                                    }

                                    Rectangle {
                                        id: itemCard
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        height: 54
                                        transformOrigin: Item.Top

                                        property real slideY: 0
                                        transform: Translate { y: itemCard.slideY }

                                        readonly property bool itemHovered: !histWrap.removing
                                            && (itemHover.hovered || itemMouse.containsMouse || delMouse.containsMouse)
                                        readonly property bool isFirst: index === 0
                                        readonly property bool isLast: index === (historyList.count - 1)
                                        readonly property real topR: itemHovered ? (isFirst ? 16 : 12) : (isFirst ? 16 : 4)
                                        readonly property real botR: itemHovered ? (isLast ? 16 : 12) : (isLast ? 16 : 4)

                                        topLeftRadius: topR
                                        topRightRadius: topR
                                        bottomLeftRadius: botR
                                        bottomRightRadius: botR

                                        color: itemHovered
                                            ? Theme.alpha(Theme.surfaceContainerHighest, 0.76)
                                            : Theme.alpha(Theme.surfaceContainerHigh, 0.58)

                                        Behavior on color { ColorAnimation { duration: 130 } }
                                        Behavior on topLeftRadius { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                        Behavior on topRightRadius { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                        Behavior on bottomLeftRadius { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                                        Behavior on bottomRightRadius { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                                        HoverHandler { id: itemHover }

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: (itemCard.itemHovered || histWrap.removing) ? 40 : 12
                                            anchors.rightMargin: 12
                                            anchors.topMargin: 6
                                            anchors.bottomMargin: 6
                                            spacing: 2

                                            Behavior on anchors.leftMargin { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }

                                            Text {
                                                Layout.fillWidth: true
                                                horizontalAlignment: Text.AlignRight
                                                elide: Text.ElideLeft
                                                text: modelData.expr
                                                color: Theme.fgSurfaceVariant
                                                font.family: Theme.fontMono
                                                font.pixelSize: 11
                                            }

                                            RowLayout {
                                                Layout.fillWidth: true
                                                spacing: 4

                                                Item { Layout.fillWidth: true }

                                                Text {
                                                    text: "="
                                                    color: Theme.alpha(Theme.primary, 0.72)
                                                    font.family: Theme.fontMono
                                                    font.pixelSize: 13
                                                    font.weight: Font.Medium
                                                }

                                                Text {
                                                    Layout.maximumWidth: Math.max(40, itemCard.width - ((itemCard.itemHovered || histWrap.removing) ? 68 : 40))
                                                    elide: Text.ElideRight
                                                    text: modelData.result
                                                    color: Theme.primary
                                                    font.family: Theme.fontMono
                                                    font.pixelSize: 15
                                                    font.weight: Font.Bold
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: itemMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (!histWrap.removing) CalcEngine.useHistoryItem(modelData.result)
                                            }
                                        }

                                        Rectangle {
                                            id: delBtn
                                            anchors.left: parent.left
                                            anchors.leftMargin: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 26
                                            height: 26
                                            radius: 13
                                            visible: opacity > 0.01
                                            opacity: itemCard.itemHovered ? 1.0 : 0.0
                                            scale: delMouse.pressed ? 0.88 : (delMouse.containsMouse ? 1.08 : (itemCard.itemHovered ? 1.0 : 0.75))
                                            color: delMouse.containsMouse
                                                ? Theme.alpha(Theme.error, 0.28)
                                                : Theme.alpha(Theme.error, 0.16)

                                            Behavior on opacity { NumberAnimation { duration: 120 } }
                                            Behavior on scale { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } }
                                            Behavior on color { ColorAnimation { duration: 110 } }

                                            Text {
                                                anchors.centerIn: parent
                                                text: "✕"
                                                color: Theme.error
                                                font.family: Theme.fontSans
                                                font.pixelSize: 12
                                                font.weight: Font.Bold
                                            }

                                            MouseArea {
                                                id: delMouse
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (!histWrap.removing) {
                                                        histWrap.removing = true
                                                        removeItemAnim.start()
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // Indicador de rolagem discreto no hover/scroll
                            Rectangle {
                                id: historyScrollTrack
                                anchors.right: parent.right
                                anchors.rightMargin: 2
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: 3
                                visible: historyList.visible && historyList.contentHeight > historyList.height + 2
                                color: "transparent"

                                readonly property bool showBar: historyAreaHover.hovered || historyList.moving

                                Rectangle {
                                    width: 3
                                    radius: 1.5
                                    y: Math.max(0, Math.min(parent.height - height, historyList.visibleArea.yPosition * parent.height))
                                    height: Math.max(24, Math.min(parent.height, historyList.visibleArea.heightRatio * parent.height))
                                    color: Theme.alpha(Theme.fgSurfaceVariant, 0.50)
                                    opacity: historyScrollTrack.showBar ? 1.0 : 0.0

                                    Behavior on opacity { NumberAnimation { duration: 160 } }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
