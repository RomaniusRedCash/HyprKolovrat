import Quickshell
import Quickshell.Io
import QtQuick

import "."

Row {
    id: micWidget
    property bool isHovering: false
    spacing: 2.5
    height: parent.height
    BaseText {
        id: micIcon
        text: SystemInfo.micIcon
        color: SystemInfo.micIconColor
        font.pointSize: 18
        height: parent.height
        anchors.verticalCenter: parent.verticalCenter
        MouseArea {
            width: mic.width + micIcon.width
            height: micIcon.height
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onWheel: (wheel) => {
                if (wheel.angleDelta.y > 0) {
                    changeMicVolumeProcess.command = ["wpctl", "set-volume", "-l", "1.0", "@DEFAULT_AUDIO_SOURCE@", "1%+"];
                } else {
                    changeMicVolumeProcess.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", "1%-"];
                }
                changeMicVolumeProcess.running = true;
            }
            onClicked: (mouse) => {
                if (mouse.button === Qt.LeftButton) {
                    changeMicVolumeProcess.command = ["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"];
                    changeMicVolumeProcess.running = true;
                } else Quickshell.execDetached(["pavucontrol"])
            }
            hoverEnabled: true
            onContainsMouseChanged: {
                if (containsMouse) {
                    isHovering = true;
                    hideTimer.stop();
                } else {
                    hideTimer.restart();
                }
            }
        }
    }
    BaseText {
        id: mic
        text: SystemInfo.micText
        height: parent.height
        Process {
            id: changeMicVolumeProcess
            command: []
            onExited: function(exitCode, exitStatus) {
                SystemInfo.updateMicStatus()
            }
        }
    }
    VolumeSlider{
        anchorItem: micWidget
        isHovering: micWidget.isHovering
        value: parseInt(mic.text.replace('%', ''))
        onSliderMoved: (val) => {
            changeMicVolumeProcess.command = ["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", val + "%"]
            changeMicVolumeProcess.running = true
            hideTimer.restart()
        }
        onHoverStatusChanged: (isHovered) => {
            if (isHovered) hideTimer.stop()
                else hideTimer.restart()
        }
    }
    Timer {
        id: hideTimer
        interval: Theme.showDuration
        onTriggered: isHovering = false
    }
}


