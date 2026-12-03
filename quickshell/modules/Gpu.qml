import QtQuick
import Quickshell.Io
import "."

Row {
    id: gpuContent
    spacing: 2.5
    height: parent.height
    BaseText {
        id: gpuIco
        text: ""
        font.pointSize: 18
        anchors.verticalCenter: parent.verticalCenter
    }
    Rectangle {
        width: 2.5
        height: parent.height
        color: "#00000000"
    }
    Row {
        id: nvidiaContent
        height: parent.height
        spacing: 2.5
        BaseText {
            id: nvidiaName
            font.pointSize: 7
            text: "nv"
            anchors.bottom: nvidiaData.bottom
        }
        BaseText {
            id: nvidiaData
            text: SystemInfo.nvidiaText
            anchors.verticalCenter: parent.verticalCenter
        }
    }
    BaseText {
        id: gpuSepor
        height: parent.height
        text: "|"
    }
    Row {
        id: amdContent
        height: parent.height
        spacing: 2.5
        BaseText {
            id: amdName
            font.pointSize: 7
            text: "amd"
            anchors.bottom: amdData.bottom
        }
        BaseText {
            id: amdData
            text: SystemInfo.amdText
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
