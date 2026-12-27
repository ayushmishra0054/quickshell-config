import QtQuick
import Quickshell.Services.Mpris

Row {
    id: root
    spacing: Theme.spacing

    // Prefer whichever player is playing, otherwise the first one
    readonly property var player: {
        const list = Mpris.players.values
        for (let i = 0; i < list.length; i++)
            if (list[i].isPlaying) return list[i]
        return list.length > 0 ? list[0] : null
    }

    visible: player !== null

    Text {
        text: "‹"
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        MouseArea {
            anchors.fill: parent
            onClicked: if (root.player) root.player.previous()
        }
    }

    Text {
        text: root.player && root.player.isPlaying ? "❚❚" : "▶"
        color: Theme.accent
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        MouseArea {
            anchors.fill: parent
            onClicked: if (root.player) root.player.togglePlaying()
        }
    }

    Text {
        text: "›"
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        MouseArea {
            anchors.fill: parent
            onClicked: if (root.player) root.player.next()
        }
    }

    Text {
        text: root.player
            ? (root.player.trackArtist ? root.player.trackArtist + " - " : "") + root.player.trackTitle
            : ""
        color: Theme.muted
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeSmall
        elide: Text.ElideRight
        width: Math.min(implicitWidth, 300)
    }
}