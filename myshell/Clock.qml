import QtQuick
import Quickshell

Text {
    id: root
    property bool showSeconds: false
    signal clicked()

    text: Qt.formatDateTime(clock.date, showSeconds ? "ddd d MMM  HH:mm:ss" : "ddd d MMM  HH:mm")
    color: Theme.foreground
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize

    SystemClock {
        id: clock
        precision: root.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.clicked()
    }
}