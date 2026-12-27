import Quickshell
import QtQuick

PanelWindow {
    id: bar
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: Theme.barBackground

        Clock {
        id: clock
        anchors.centerIn: parent
        onClicked: if (Date.now() - calendar.closedAt > 300) calendar.visible = !calendar.visible
    }

    Weather {
        anchors.right: clock.left
        anchors.rightMargin: Theme.padding * 2
        anchors.verticalCenter: parent.verticalCenter
    }

    Calendar {
        id: calendar
        barWindow: bar
    }

    Workspaces {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: Theme.padding
    }

    Media {
        anchors.right: volume.left
        anchors.rightMargin: Theme.padding * 2
        anchors.verticalCenter: parent.verticalCenter
    }

    Volume {
        id: volume
        anchors.right: settingsButton.left
        anchors.rightMargin: Theme.padding * 2
        anchors.verticalCenter: parent.verticalCenter
    }
    Text {
        id: settingsButton
        anchors.right: parent.right
        anchors.rightMargin: Theme.padding
        anchors.verticalCenter: parent.verticalCenter
        text: "\uf013"
        color: Theme.accent
        font.family: Theme.iconFont
        font.pixelSize: Theme.fontSize + 2

        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            onClicked: if (Date.now() - quickSettings.closedAt > 300) quickSettings.visible = !quickSettings.visible
        }
    }

    QuickSettings {
        id: quickSettings
        barWindow: bar
    }
}