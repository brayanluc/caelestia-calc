import QtQuick

Item {
    id: btn

    property string label: ""
    property string flashToken: ""
    property color bgColor: Theme.alpha(Theme.surfaceContainerHigh, 0.44)
    property color fgColor: Theme.fgSurface
    property color trailColor: Theme.primary
    property color borderColor: Theme.alpha(Theme.fgSurface, 0.07)
    property string fontFamily: Theme.fontSans
    property int fontSize: 18
    property int fontWeight: Font.Medium
    property bool isPill: true
    property real baseRadius: 20
    signal triggered()

    implicitWidth: 48
    implicitHeight: 48

    property bool keyPressed: false

    readonly property bool hovered: mouse.containsMouse
    readonly property bool active: mouse.pressed || keyPressed
    readonly property real pillMaxRadius: Math.min(width, height) / 2
    readonly property real targetRadius: active
        ? 12
        : (isPill ? pillMaxRadius : (hovered ? Math.min(pillMaxRadius, baseRadius + 4) : baseRadius))

    function triggerPhysicalPress(fromKeyboard) {
        if (fromKeyboard) {
            keyPressed = true
            keyReleaseTimer.restart()
        }
        trailAnim.restart()
    }

    Timer {
        id: keyReleaseTimer
        interval: 115
        onTriggered: btn.keyPressed = false
    }

    Connections {
        target: CalcEngine
        function onButtonFlash(token) {
            if (btn.flashToken !== "" && token === btn.flashToken) {
                btn.triggerPhysicalPress(true)
            }
        }
    }

    scale: active ? 0.91 : (hovered ? 1.03 : 1.0)
    Behavior on scale {
        SpringAnimation { spring: 5.4; damping: 0.27 }
    }

    Rectangle {
        id: pill
        anchors.fill: parent
        color: btn.bgColor
        radius: btn.targetRadius
        border.width: 1
        border.color: btn.hovered ? Theme.alpha(Theme.fgSurface, 0.18) : btn.borderColor

        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on border.color { ColorAnimation { duration: 130 } }
        Behavior on radius {
            NumberAnimation { duration: 180; easing.type: Easing.OutBack }
        }

        // StateLayer hover/press
        Rectangle {
            anchors.fill: parent
            radius: pill.radius
            color: btn.fgColor
            opacity: btn.active ? 0.16 : (btn.hovered ? 0.08 : 0.0)
            Behavior on opacity { NumberAnimation { duration: 110 } }
        }

        // Rastro de cor M3E com fadeout rápido após clique ou tecla
        Rectangle {
            id: trailLayer
            anchors.fill: parent
            radius: pill.radius
            color: btn.trailColor
            border.width: 1.5
            border.color: btn.trailColor
            opacity: 0.0
            scale: 0.94

            ParallelAnimation {
                id: trailAnim
                NumberAnimation {
                    target: trailLayer
                    property: "scale"
                    from: 0.94
                    to: 1.0
                    duration: 260
                    easing.type: Easing.OutCubic
                }
                SequentialAnimation {
                    NumberAnimation {
                        target: trailLayer
                        property: "opacity"
                        to: 0.34
                        duration: 45
                        easing.type: Easing.OutQuad
                    }
                    NumberAnimation {
                        target: trailLayer
                        property: "opacity"
                        to: 0.0
                        duration: 310
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 2.5
            visible: btn.label === "="

            Repeater {
                model: 2
                Rectangle {
                    width: 12
                    height: 2.5
                    radius: 1.25
                    color: btn.fgColor
                    antialiasing: true
                }
            }
        }

        Text {
            anchors.centerIn: parent
            visible: btn.label !== "="
            text: btn.label
            color: btn.fgColor
            font.family: btn.fontFamily
            font.pixelSize: btn.fontSize
            font.weight: btn.fontWeight
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: {
            if (btn.flashToken === "") btn.triggerPhysicalPress(false)
        }
        onClicked: btn.triggered()
    }
}
