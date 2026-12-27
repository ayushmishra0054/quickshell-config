import QtQuick
import Quickshell.Services.Pipewire

Item {
    id: root
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false

    PwObjectTracker { objects: [root.sink] }

    function iconFor() {
        if (muted || volume === 0) return "\uf026"   // volume off
        if (volume < 0.5) return "\uf027"            // volume down
        return "\uf028"                              // volume up
    }

    Row {
        id: row
        spacing: Theme.spacing

        Text {
            text: root.iconFor()
            color: root.muted ? Theme.muted : Theme.accent
            font.family: Theme.iconFont
            font.pixelSize: Theme.fontSize
        }
        Text {
            text: root.muted ? "muted" : Math.round(root.volume * 100) + "%"
            color: root.muted ? Theme.muted : Theme.foreground
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: if (root.sink && root.sink.audio) root.sink.audio.muted = !root.sink.audio.muted
        onWheel: wheel => {
            if (!root.sink || !root.sink.audio) return
            const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05
            root.sink.audio.volume = Math.max(0, Math.min(1, root.volume + step))
        }
    }
}