import QtQuick
import Quickshell.Io
import "."

BaseText {
    id: kolovrat
    text: SystemInfo.kolovratText
    font.pointSize: 18
    anchors.verticalCenter: parent.verticalCenter
    width: 20
    horizontalAlignment: Text.AlignHCenter
}
