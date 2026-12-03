import QtQuick
import Quickshell.Io
import "."

Row {
    id: ramWidget
    spacing: 2.5
    anchors.verticalCenter: parent.verticalCenter
    BaseText {
        id: ramIco
        text: "מ"
        height: parent.height
        font.pointSize: 18
        MouseArea {
            width: parent.width + ramData.width
            height: parent.height
            acceptedButtons: Qt.LeftButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    SystemInfo.isGb = !SystemInfo.isGb
                }
                SystemInfo.updateRamStatus()
            }
        }
    }
    BaseText {
        id: ramData
        text: SystemInfo.ramText
        anchors.verticalCenter: parent.verticalCenter
    }
}
