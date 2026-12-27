import Quickshell.Hyprland
import QtQuick

Row {
    spacing: Theme.spacing

    Repeater {
        model: Hyprland.workspaces.values

        Rectangle {
            required property var modelData

            visible: modelData.id > 0   // hides special workspaces
            width: 24
            height: 24
            radius: Theme.radius
            color: modelData.focused ? Theme.accent : Theme.surface

            Text {
                anchors.centerIn: parent
                text: modelData.id
                color: modelData.focused ? Theme.background : Theme.foreground
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + modelData.id + " })")
            }
        }
    }
}