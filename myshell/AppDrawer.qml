import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: root
    property bool open: false

    // Visible, sorted, filtered apps
    readonly property var results: {
        const q = search.text.toLowerCase()
        const all = DesktopEntries.applications.values
        const out = []
        for (let i = 0; i < all.length; i++) {
            const e = all[i]
            if (!e.noDisplay && e.name.toLowerCase().includes(q))
                out.push(e)
        }
        out.sort((a, b) => a.name.localeCompare(b.name))
        return out
    }

    function launch(index) {
        const e = results[index]
        if (e) {
            e.execute()
            open = false
        }
    }

    IpcHandler {
        target: "drawer"
        function toggle(): void { root.open = !root.open }
    }

    PanelWindow {
        visible: root.open
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        onVisibleChanged: {
            onVisibleChanged: if (visible) {
                search.text = ""
                list.currentIndex = 0
                search.forceActiveFocus()
            } 
        }

        Timer { id: grabTimer; interval: 60; onTriggered: grab.active = true }

        MouseArea {
            anchors.fill: parent
            onClicked: root.open = false
        }

        Rectangle {
            anchors.centerIn: parent
            width: 520
            height: 440

            MouseArea { anchors.fill: parent }   // swallow clicks on the card
            radius: Theme.radius * 2
            color: Theme.surfaceGlass

            Column {
                anchors.fill: parent
                anchors.margins: Theme.padding * 1.5
                spacing: Theme.spacing

                TextInput {
                    id: search
                    width: parent.width
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize + 2
                    onTextChanged: list.currentIndex = 0
                    Keys.onEscapePressed: root.open = false
                    Keys.onDownPressed: list.incrementCurrentIndex()
                    Keys.onUpPressed: list.decrementCurrentIndex()
                    Keys.onReturnPressed: root.launch(list.currentIndex)

                    Text {
                        visible: search.text === ""
                        text: "Search apps…"
                        color: Theme.muted
                        font: search.font
                    }
                }

                ListView {
                    id: list
                    width: parent.width
                    height: parent.height - search.height - parent.spacing
                    clip: true
                    model: root.results
                    currentIndex: 0

                    delegate: Rectangle {
                        required property var modelData
                        required property int index
                        width: list.width
                        height: 36
                        radius: Theme.radius
                        color: ListView.isCurrentItem ? Theme.surface : "transparent"

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: Theme.spacing
                            spacing: Theme.spacing

                            Image {
                                width: 24
                                height: 24
                                sourceSize: Qt.size(24, 24)
                                source: Quickshell.iconPath(modelData.icon, "application-x-executable")
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: modelData.name
                                color: Theme.foreground
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSize
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.launch(index)
                        }
                    }
                }
            }
        }
    }
}