import Quickshell
import Quickshell.Io
import QtQuick

Row {
    id: palyerContent
    height: parent.height
    anchors.verticalCenter: parent.verticalCenter
    BaseText {
        id: redo
        text: "⏮"
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        width: contentWidth + 5
        horizontalAlignment: Text.AlignLeft
        color: redoArea.containsMouse ? Theme.toolTipText : Theme.text
        MouseArea {
            id: redoArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            onClicked: (mouse) => {
                    Quickshell.execDetached(["playerctl", "previous"])
            }
        }
    }
    BaseText {
        id: playPause
        text: SystemInfo.playPauseText
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        width: contentWidth + 10
        horizontalAlignment: Text.AlignHCenter
        color: playPauseArea.containsMouse ? Theme.toolTipText : Theme.text
        MouseArea {
            id: playPauseArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button == Qt.LeftButton)
                    playPauseProcess.running = true;
            }
        }
        Process {
            id: playPauseProcess
            running: false
            command: ["playerctl", "play-pause"];
            onExited: {
                SystemInfo.updatePlayStatus()
            }
        }
    }
    BaseText {
        id: next
        text:"⏭"
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height
        width: contentWidth + 5
        horizontalAlignment: Text.AlignRight
        color: nextArea.containsMouse ? Theme.toolTipText : Theme.text
        MouseArea {
            id: nextArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            onClicked: (mouse) => {
                Quickshell.execDetached(["playerctl", "next"])
            }
        }
    }
    HoverHandler {
        onHoveredChanged: {
            if (hovered) root.showPlayer(palyerContent);
            else root.hideTimer.restart();
        }
    }
}
