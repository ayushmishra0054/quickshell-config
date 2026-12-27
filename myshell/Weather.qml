import QtQuick
import Quickshell.Io

Item {
    id: root
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    // CHANGE THESE to your location (placeholders below are New Delhi)
    readonly property real lat: 28.58
    readonly property real lon: 77.33

   
    property string icon: "\ue312"
    property string temp: ""

    readonly property string url:
        "https://api.open-meteo.com/v1/forecast?latitude=" + lat +
        "&longitude=" + lon + "&current=temperature_2m,weather_code&timezone=auto"

    function iconFor(code) {
        if (code === 0) return "\ue30d"                       // sunny
        if (code <= 2) return "\ue302"                        // partly cloudy
        if (code === 3) return "\ue312"                       // cloud
        if (code === 45 || code === 48) return "\ue313"       // fog
        if (code >= 51 && code <= 57) return "\ue316"         // drizzle
        if ((code >= 61 && code <= 67) || (code >= 80 && code <= 82)) return "\ue318"  // rain
        if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "\ue31a"  // snow
        if (code >= 95) return "\ue31d"                       // thunderstorm
        return "\ue312"
    }

    Row {
        id: row
        spacing: Theme.spacing

        Text {
            text: root.icon
            color: Theme.accent
            font.family: Theme.iconFont
            font.pixelSize: Theme.fontSize
        }
        Text {
            text: root.temp
            color: Theme.foreground
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize
        }
    }

    Process {
        id: fetch
        command: ["curl", "-sf", "--max-time", "10", root.url]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const c = JSON.parse(text).current
                    root.temp = Math.round(c.temperature_2m) + "°"
                    root.icon = root.iconFor(c.weather_code)
                } catch (e) {
                    console.log("weather fetch failed:", e)
                }
            }
        }
    }

    Timer {
        interval: 15 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: fetch.running = true
    }
}