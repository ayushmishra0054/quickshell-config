import QtQuick
import Quickshell
import Quickshell.Hyprland

PopupWindow {
    id: root
    required property var barWindow

    anchor.window: barWindow
    anchor.rect.x: (barWindow.width - width) / 2
    anchor.rect.y: barWindow.height + 6
    implicitWidth: 300
    implicitHeight: 300
    color: Theme.panelBackground

    property date shown: new Date()

    property double closedAt: 0

    // close on clicking elsewhere
    HyprlandFocusGrab {
        id: grab
        windows: [root]
        onActiveChanged: console.log("grab active:", active)
        onCleared: {
            root.closedAt = Date.now()
            root.visible = false
        }
    }

    Timer {
        id: grabTimer
        interval: 60
        onTriggered: grab.active = true
    }

    onVisibleChanged: {
        if (visible) {
            shown = new Date()
            grabTimer.restart()
        } else {
            grabTimer.stop()
            grab.active = false
        }
    }

    // 6 weeks of dates, Monday first
    readonly property var cells: {
        const y = shown.getFullYear()
        const m = shown.getMonth()
        const offset = (new Date(y, m, 1).getDay() + 6) % 7
        const out = []
        for (let i = 0; i < 42; i++)
            out.push(new Date(y, m, 1 - offset + i))
        return out
    }

    function shiftMonth(n) {
        shown = new Date(shown.getFullYear(), shown.getMonth() + n, 1)
    }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radius * 2
        color: Theme.surfaceGlass

        Column {
            anchors.fill: parent
            anchors.margins: Theme.padding * 1.5
            spacing: Theme.spacing

            Item {
                width: parent.width
                height: 28

                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: "‹"
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 4
                    MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: root.shiftMonth(-1) }
                }
                Text {
                    anchors.centerIn: parent
                    text: Qt.formatDate(root.shown, "MMMM yyyy")
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    font.bold: true
                }
                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: "›"
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 4
                    MouseArea { anchors.fill: parent; anchors.margins: -6; onClicked: root.shiftMonth(1) }
                }
            }

            Grid {
                columns: 7
                width: parent.width
                Repeater {
                    model: ["M", "T", "W", "T", "F", "S", "S"]
                    Text {
                        required property string modelData
                        width: parent.width / 7
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }

            Grid {
                columns: 7
                width: parent.width
                Repeater {
                    model: root.cells
                    Rectangle {
                        required property var modelData
                        readonly property bool isToday: Qt.formatDate(modelData, "yyyyMMdd") === Qt.formatDate(new Date(), "yyyyMMdd")
                        width: parent.width / 7
                        height: 30
                        radius: Theme.radius
                        color: isToday ? Theme.accent : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData.getDate()
                            color: parent.isToday ? Theme.background
                                 : modelData.getMonth() === root.shown.getMonth() ? Theme.foreground
                                 : Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }
                }
            }
        }
    }
}