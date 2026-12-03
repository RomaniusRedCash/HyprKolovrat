//@ pragma UseQApplication
import Quickshell
import QtQuick
import "./modules"

ShellRoot {
    id: root
    Instantiator {
        model: Quickshell.screens
        delegate: Bar {
            required property var modelData
            screen: modelData
            startWS: {
                if (modelData.name === "DVI-I-1") return 1
                    if (modelData.name === "DP-1") return 11
                return 21
            }
        }
    }
    function showPlayer(anchor) {
        hideTimer.stop();
        winPlayer.anchorItem = anchor;
        winPlayer.isHovering = true;
    }
    Timer {
        id: hideTimer
        interval: Theme.showDuration
        onTriggered: winPlayer.isHovering = false;
    }
    WinPlayer {
        id: winPlayer
        anchorItem: root
        isHovering: false
        onHoverStatusChanged: (isHovered) => {
            if (isHovered) hideTimer.stop();
            else hideTimer.restart();
        }
    }
    LockScreen {}
}
