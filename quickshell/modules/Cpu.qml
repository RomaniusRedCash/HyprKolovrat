import QtQuick
import Quickshell.Io
import "."

Row {
    spacing: 2.5
    height: parent.height
    BaseText {
        id: cpuIco
        text: ""
        font.pointSize: 18
        height: parent.height
    }

    BaseText {
        id: cpuUsage
        text: SystemInfo.cpuText
        anchors.verticalCenter: parent.verticalCenter
        MouseArea {
            id: widgetMouseArea
            anchors.fill: parent
            hoverEnabled: true
            onContainsMouseChanged: {
                if (containsMouse) {
                    SystemInfo.cpuIsAll = true
                } else {
                    SystemInfo.cpuIsAll = false
                }
            }
        }
        Tooltip {
            id: cpuUsageTooltip
            anchorItem: cpuUsage
            text: SystemInfo.cpuTooltipText
            visible: widgetMouseArea.containsMouse
        }
    }
    Rectangle{
        width: 2.5
        height: 20
        color: "#00ffffff"
    }
    BaseText {
        id: cpuTemper
        text: SystemInfo.cpuTemperText
        anchors.verticalCenter: parent.verticalCenter
    }
}
