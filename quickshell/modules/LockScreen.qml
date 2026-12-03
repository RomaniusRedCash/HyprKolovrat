import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import Quickshell.Io
import QtQuick.Controls

import "./modules"

Scope {
    id: lockScreen
    property string password: ""
    property string errorMsg: ""
    property color colorInp: "#80000000"
    IpcHandler {
        target: "lock"
        function lock(): void {
            lockScreen.password = ""
            SystemInfo.locked = true
        }
        function unlock(): void {
            lockScreen.password = ""
            SystemInfo.locked = false
        }
    }
    PamContext {
        id: pam
        configDirectory: "pam"
        config: "password.conf"

        onPamMessage: {
            if (this.responseRequired) {
                this.respond(lockScreen.password)
            }
        }

        onCompleted: result => {
            lockScreen.password = ""
            if (result === PamResult.Success) {
                lockScreen.errorMsg = ""
                SystemInfo.locked = false
            } else {
                lockScreen.errorMsg = "Неверный пароль"
                lockScreen.colorInp = Theme.bg
            }
        }
    }
    WlSessionLock {
        id: sessionLock
        locked: SystemInfo.locked
        WlSessionLockSurface {
            Rectangle {
                anchors.fill: parent
                color: Theme.border
                Rectangle {
                    width: 1920 - wallper.width
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    border.width: 2
                    border.color: Theme.bg
                    color: Theme.bg2
                    Column {
                        anchors.centerIn: parent
                        padding: 8
                        spacing: 14
                        BaseText {
                            id: clock
                            text: SystemInfo.clockTimeLockText
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.pointSize: 100
                        }
                        BaseText {
                            id: date
                            text: SystemInfo.dateLockText
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.pointSize: 24
                        }
                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: avatar.height + 4
                            width: avatar.width + 4
                            border.width: 2
                            border.color: Theme.bg
                            Image {
                                anchors.centerIn: parent
                                id: avatar
                                height: 120
                                width: 120
                                source: Quickshell.env("MAIN_CONFIG_FOLDER") + "/avatar.png"
                            }
                        }
                        BaseText {
                            id: name
                            font.pointSize: 14
                            anchors.horizontalCenter: parent.horizontalCenter
                            Process {
                                command: ["sh", "-c", "getent passwd \"$USER\" | cut -d: -f5 | cut -d, -f1"]
                                running: true
                                stdout: SplitParser {
                                    onRead: data => {name.text = "Плотуню, " + data.trim() + "!"}
                                }
                            }
                        }
                        TextField {
                            id: inpText
                            anchors.horizontalCenter: parent.horizontalCenter
                            font.family: Theme.globalFontFamily
                            font.pointSize: 8
                            echoMode: TextInput.Password
                            focus: true
                            text: lockScreen.password
                            placeholderTextColor: lockScreen.colorInp
                            placeholderText: {if (lockScreen.errorMsg == "") return "Введите пароль..."; else return lockScreen.errorMsg }
                            onTextChanged: {
                                lockScreen.password = text
                                if (lockScreen.errorMsg.length > 0) {
                                    lockScreen.errorMsg = ""
                                    lockScreen.colorInp = "#80000000"
                                }
                            }
                            onAccepted: {
                                if (lockScreen.password.length > 0 && !pam.active) {
                                    pam.start()
                                }
                            }
                            Component.onCompleted: forceActiveFocus()
                        }
                    }
                }
                Image {
                    id: wallper
                    anchors.right: parent.right
                    source: Quickshell.env("MAIN_CONFIG_FOLDER") + "/hyprland/wallper.png"
                    fillMode: Image.PreserveAspectFit
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                }
            }
        }
    }
}
