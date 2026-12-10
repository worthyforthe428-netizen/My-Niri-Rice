// voice-type recording overlay: a click-through pill at the bottom of the
// screen showing live microphone level while dictation is recording.
// Started and killed by the voice-type script.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root

    readonly property int barCount: 36
    readonly property string meterPath: Quickshell.shellDir + "/../meter.py"
    property var levels: Array(barCount).fill(0)
    property int elapsedSec: 0

    Process {
        running: true
        command: ["python3", "-u", root.meterPath]
        stdout: SplitParser {
            onRead: line => {
                const v = parseFloat(line);
                if (!isNaN(v))
                    root.levels = root.levels.slice(1).concat([v]);
            }
        }
    }

    Timer {
        interval: 1000; running: true; repeat: true
        onTriggered: root.elapsedSec += 1
    }

    PanelWindow {
        anchors.bottom: true
        margins.bottom: 56
        implicitWidth: 360
        implicitHeight: 60
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "voice-type"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}   // click-through

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: "#e61a1b26"
            border.color: "#33ffffff"
            border.width: 1

            Rectangle {   // pulsing "recording" dot
                id: dot
                width: 12; height: 12; radius: 6
                color: "#f7768e"
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.3; duration: 600; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1.0; duration: 600; easing.type: Easing.InOutSine }
                }
            }

            Row {   // scrolling level history, newest on the right
                id: bars
                spacing: 3
                anchors.left: dot.right
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                height: 36

                Repeater {
                    model: root.barCount
                    Rectangle {
                        required property int index
                        readonly property real level: root.levels[index]
                        width: 4
                        radius: 2
                        height: Math.max(4, level * bars.height)
                        anchors.verticalCenter: parent.verticalCenter
                        color: level > 0.85 ? "#ff9e64" : "#7aa2f7"
                        opacity: 0.45 + 0.55 * (index / root.barCount)
                        Behavior on height { NumberAnimation { duration: 50 } }
                    }
                }
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                color: "#c0caf5"
                font.pixelSize: 15
                font.family: "monospace"
                text: Math.floor(root.elapsedSec / 60) + ":" + String(root.elapsedSec % 60).padStart(2, "0")
            }
        }
    }
}
