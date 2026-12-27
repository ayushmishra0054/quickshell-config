// QuickSettings.qml: the popup that opens from the cog in the bar
//
// Contents:
//   1. Window and position
//   2. State (what the popup knows)
//   3. Open / close behaviour
//   4. Wi-Fi commands (nmcli)
//   5. UI: Wi-Fi switch
//   6. UI: network list
//   7. UI: power buttons

import QtQuick
import QtQuick.Effects          // hover shadow
import Quickshell
import Quickshell.Io            // Process: run commands and read output
import Quickshell.Hyprland      // close on outside click

PopupWindow {
    id: root

    // ===== 1. WINDOW AND POSITION =====
    required property var barWindow                       // passed in by Bar.qml
    anchor.window: barWindow
    anchor.rect.x: barWindow.width - width - Theme.padding   // hug the right edge
    anchor.rect.y: barWindow.height + 6                      // gap below the bar
    implicitWidth: 320                                       // popup width
    implicitHeight: content.implicitHeight + Theme.padding * 3   // grows to fit
    color: "transparent"

    // ===== 2. STATE =====
    property double closedAt: 0       // stops the cog instantly reopening it
    property bool wifiOn: true
    property var networks: []         // [{ssid, signal, inUse}]
    property string connected: ""     // names of active connections

    function refresh() {
        radio.running = true
        scan.running = true
        active.running = true
    }

    // ===== 3. OPEN / CLOSE =====
    onVisibleChanged: {
        if (visible) {
            refresh()
            grabTimer.restart()
        } else {
            grabTimer.stop()
            grab.active = false
        }
    }

    HyprlandFocusGrab {               // click outside = close
        id: grab
        windows: [root]
        onCleared: {
            root.closedAt = Date.now()
            root.visible = false
        }
    }
    // the grab must start just after the window appears
    Timer { id: grabTimer; interval: 60; onTriggered: grab.active = true }
    // re-check Wi-Fi a moment after changing something
    Timer { id: refreshTimer; interval: 2500; onTriggered: root.refresh() }

    // ===== 4. WI-FI COMMANDS =====

    // Is the Wi-Fi radio on?
    Process {
        id: radio
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector { onStreamFinished: root.wifiOn = text.trim() === "enabled" }
    }

    // What are we connected to? (wired or wireless)
    Process {
        id: active
        command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show", "--active"]
        stdout: StdioCollector {
            onStreamFinished: {
                const names = []
                const lines = text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    if (!lines[i]) continue
                    const f = lines[i].split(":")
                    if (f[f.length - 1] === "loopback") continue
                    names.push(f.slice(0, -1).join(":"))
                }
                root.connected = names.join(", ")
            }
        }
    }

    // Which networks are in range?
    Process {
        id: scan
        command: ["nmcli", "-t", "-f", "IN-USE,SIGNAL,SSID", "dev", "wifi", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const best = {}           // one entry per network name
                const lines = text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    if (!lines[i]) continue
                    const p = lines[i].split(":")
                    const ssid = p.slice(2).join(":").replace(/\\:/g, ":")
                    if (!ssid) continue
                    const entry = { ssid: ssid, signal: parseInt(p[1]) || 0, inUse: p[0] === "*" }
                    const old = best[ssid]
                    if (!old || entry.inUse || (!old.inUse && entry.signal > old.signal))
                        best[ssid] = entry
                }
                const out = Object.keys(best).map(k => best[k])
                // connected first, then strongest
                out.sort((a, b) => (b.inUse - a.inUse) || (b.signal - a.signal))
                root.networks = out
            }
        }
    }

    Rectangle {                        // popup background
        anchors.fill: parent
        radius: Theme.radius * 2
        color: Theme.panelBackground

        Column {                       // everything stacks top to bottom
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Theme.padding * 1.5
            spacing: Theme.spacing * 1.5

            // ===== 5. UI: WI-FI SWITCH =====
            Item {
                width: content.width
                height: 28

                Row {                  // icon + title
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.spacing
                    Text {
                        text: "\uf1eb"
                        color: Theme.accent
                        font.family: Theme.iconFont
                        font.pixelSize: Theme.fontSize
                    }
                    Text {
                        text: "Wi-Fi"
                        color: Theme.foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSize
                        font.bold: true
                    }
                }

                Rectangle {            // switch track
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 42
                    height: 22
                    radius: 11
                    color: root.wifiOn ? Theme.accent : Theme.surface

                    Rectangle {        // switch knob
                        width: 16
                        height: 16
                        radius: 8
                        anchors.verticalCenter: parent.verticalCenter
                        x: root.wifiOn ? parent.width - width - 3 : 3
                        color: Theme.foreground
                        Behavior on x { NumberAnimation { duration: 120 } }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            Quickshell.execDetached(["nmcli", "radio", "wifi", root.wifiOn ? "off" : "on"])
                            root.wifiOn = !root.wifiOn
                            refreshTimer.restart()
                        }
                    }
                }
            }

            // ===== 6. UI: NETWORK LIST =====
            Text {                     // "Connected: ..." line
                width: content.width
                visible: root.connected !== ""
                text: "Connected: " + root.connected
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideRight
            }

            Text {                     // shown when the list is empty
                visible: root.networks.length === 0
                text: root.wifiOn ? "No Wi-Fi networks found" : "Wi-Fi is off"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }

            Repeater {
                model: root.networks.slice(0, 6)      // show at most 6

                Rectangle {            // one network row
                    required property var modelData
                    width: content.width
                    height: 30
                    radius: Theme.radius
                    color: modelData.inUse ? Theme.surface
                         : rowArea.containsMouse ? Qt.lighter(Theme.panelBackground, 1.6)
                         : "transparent"
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {             // name
                        anchors.left: parent.left
                        anchors.leftMargin: Theme.spacing
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 70
                        text: modelData.ssid
                        color: Theme.foreground
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                        elide: Text.ElideRight
                    }
                    Text {             // signal strength
                        anchors.right: parent.right
                        anchors.rightMargin: Theme.spacing
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.signal + "%"
                        color: Theme.muted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                    }
                    MouseArea {        // click to connect (saved networks)
                        id: rowArea
                        hoverEnabled: true
                        anchors.fill: parent
                        onClicked: {
                            if (!modelData.inUse)
                                Quickshell.execDetached(["nmcli", "dev", "wifi", "connect", modelData.ssid])
                            refreshTimer.restart()
                        }
                    }
                }
            }
            
            // ===== NOTIFICATION HISTORY =====
            Item {                     // title + Clear all
                width: content.width
                height: 24
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Notifications"
                    color: Theme.foreground
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSize
                    font.bold: true
                }
                Text {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: NotificationStore.history.length > 0
                    text: "Clear all"
                    color: Theme.accent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        onClicked: NotificationStore.clearAll()
                    }
                }
            }

            Text {                     // empty state
                visible: NotificationStore.history.length === 0
                text: "Nothing new"
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }

            ListView {                 // scrolls past 220 px
                width: content.width
                height: Math.min(contentHeight, 220)
                visible: count > 0
                clip: true
                spacing: 4
                model: ScriptModel { values: NotificationStore.history }

                delegate: Rectangle {
                    id: item
                    required property var modelData
                    width: ListView.view.width
                    height: info.implicitHeight + 12
                    radius: Theme.radius
                    color: Theme.surface

                    Column {
                        id: info
                        x: 8
                        y: 6
                        width: parent.width - 40
                        Text {
                            width: parent.width
                            text: item.modelData.summary
                            color: Theme.foreground
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: item.modelData.body
                            color: Theme.muted
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                    }
                    Text {             // dismiss one
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: "✕"
                        color: Theme.muted
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -8
                            onClicked: item.modelData.dismiss()
                        }
                    }
                }
            }
            // ===== 7. UI: POWER BUTTONS =====
            Row {
                id: powerRow
                spacing: Theme.spacing
                readonly property real buttonWidth: (content.width - spacing * 3) / 4

                Repeater {
                    // add or change buttons here; confirm: true needs two clicks
                    // (if you add a fifth, update the "3" and "4" just above)
                    model: [
                        { icon: "\uf023", label: "Lock",     cmd: ["hyprlock"],                             confirm: false },
                        { icon: "\uf08b", label: "Log out",  cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"], confirm: true },
                        { icon: "\uf021", label: "Reboot",   cmd: ["systemctl", "reboot"],                  confirm: true },
                        { icon: "\uf011", label: "Shutdown", cmd: ["systemctl", "poweroff"],                confirm: true }
                    ]

                    Rectangle {
                        id: btn
                        required property var modelData
                        property bool armed: false        // true = showing "Sure?"
                        width: powerRow.buttonWidth
                        height: 56
                        radius: Theme.radius
                        color: armed ? Theme.error
                             : area.containsMouse ? Qt.lighter(Theme.surface, 1.5)
                             : Theme.surface
                        Behavior on color { ColorAnimation { duration: 120 } }

                        // hover shadow
                        layer.enabled: area.containsMouse
                        layer.effect: MultiEffect {
                            autoPaddingEnabled: true
                            shadowEnabled: true
                            shadowBlur: 0.8
                            shadowVerticalOffset: 3
                            shadowOpacity: 0.5
                            shadowColor: "black"
                        }

                        // give up on "Sure?" after 3 seconds
                        Timer { id: disarm; interval: 3000; onTriggered: btn.armed = false }

                        Column {       // icon above label
                            anchors.centerIn: parent
                            spacing: 4
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: btn.modelData.icon
                                color: btn.armed ? Theme.background : Theme.accent
                                font.family: Theme.iconFont
                                font.pixelSize: Theme.fontSize + 2
                            }
                            Text {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: btn.armed ? "Sure?" : btn.modelData.label
                                color: btn.armed ? Theme.background : Theme.foreground
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                            }
                        }

                        MouseArea {
                            id: area
                            hoverEnabled: true
                            anchors.fill: parent
                            onClicked: {
                                if (btn.modelData.confirm && !btn.armed) {
                                    btn.armed = true
                                    disarm.restart()
                                    return
                                }
                                root.visible = false
                                Quickshell.execDetached(btn.modelData.cmd)
                            }
                        }
                    }
                }
            }
        }
    }
}