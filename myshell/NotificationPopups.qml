import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Services.Notifications

PanelWindow {
    anchors { top: true; right: true }
    margins.top: Theme.barHeight
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: NotificationStore.toasts.length > 0
    implicitWidth: 360 + 48
    implicitHeight: Math.max(1, column.implicitHeight + 48)

    Column {
        id: column
        x: 24
        y: 24
        width: 360
        spacing: Theme.spacing

        Repeater {
            model: ScriptModel { values: NotificationStore.toasts }

            Rectangle {
                id: card
                required property var modelData
                readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
                width: column.width
                height: body.implicitHeight + Theme.padding * 2
                radius: Theme.radius
                color: Theme.surfaceGlass

                layer.enabled: true
                layer.effect: MultiEffect {
                    autoPaddingEnabled: true
                    shadowEnabled: true
                    shadowBlur: 1.0
                    shadowVerticalOffset: 4
                    shadowOpacity: 0.5
                    shadowColor: card.critical ? Theme.error : "black"
                }

                Column {
                    id: body
                    x: Theme.padding
                    y: Theme.padding
                    width: parent.width - Theme.padding * 2
                    spacing: 4
                    Text {
                        width: parent.width
                        text: card.modelData.summary
                        color: Theme.foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.bold: true
                        wrapMode: Text.Wrap
                    }
                    Text {
                        width: parent.width
                        visible: text !== ""
                        text: card.modelData.body
                        color: Theme.foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                        wrapMode: Text.Wrap
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: NotificationStore.hideToast(card.modelData)
                }

                Timer {                       // critical ones wait for a click
                    interval: 5000
                    running: !card.critical
                    onTriggered: NotificationStore.hideToast(card.modelData)
                }
            }
        }
    }
}