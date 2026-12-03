pragma Singleton
import QtQuick
import Quickshell.Io
import Quickshell

Singleton {
    id: systemInfo
    property string cpuText: "0%"
    property string cpuTooltipText: ""
    property string cpuTemperText: "0°C"
    property string clockTimeLockText: "00:00:00"
    property string dateLockText: "00:00:00"
    property string kolovratText: ""
    property string nvidiaText: ""
    property string amdText: ""
    property string micIcon: ""
    property string micText: ""
    property string playPauseText: ""
    property string playPause: ""
    property string ramText: ""
    property string soundIcon: ""
    property string soundText: ""
    property bool locked: true
    property bool cpuIsAll: false
    property bool isGb: false
    property color micIconColor: Theme.text
    property color soundIconColor: Theme.text

    Process {
        id: cpuUsageProcess
        command: ["sh", "-c", "~/.config/quickshell/modules/cpu_parcer/cpu_parcer"]
        running: true
        stdout: StdioCollector {
            waitForEnd: false
            onTextChanged: {
                let rawText = this.text.trim();
                if (!rawText) return;
                let lastLine = rawText.split("\n")
                lastLine = lastLine[lastLine.length - 1].split(' ');
                systemInfo.cpuText = lastLine[0]+'%'
                if (systemInfo.cpuIsAll) {
                    let str = ""
                    for (let i = 1; i < lastLine.length; i++) {
                        str += "core " + i + ": " + lastLine[i] + '%';
                        if (i + 1 < lastLine.length) {str+='\n'}
                    }
                    systemInfo.cpuTooltipText = str
                }
            }
        }
    }
    Process {
        id: cpuTemperProcess
        command: ["cat", "/sys/class/hwmon/hwmon3/temp1_input"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                let data = this.text.trim()
                if (!data) return
                    systemInfo.cpuTemperText = parseInt(data)/1000 + "°C"
            }
        }
    }
    Process {
        id: colovratProcess
        command: ["sh", "-c", "~/.config/quickshell/modules/colovrat/colovrat 75"]
        running: true
        stdout: StdioCollector {
            waitForEnd: false
            onTextChanged: {
                let lines = this.text.split('\r');
                if (lines.length > 0) {
                    lines = lines[lines.length - 1].trim();
                    systemInfo.kolovratText = lines;
                }
            }
        }
    }
    Process {
        id: nvidiaProcess
        command: ["nvidia-smi","--query-gpu=temperature.gpu,utilization.gpu", "--format=csv,noheader,nounits"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                let data = this.text.trim();
                if (!data) {return;};
                data = data.split(", ");
                systemInfo.nvidiaText = data[0] + "°C " + data[1] + '%';
            }
        }
    }
    Process {
        id: amdProcess
        command: ["cat", "/sys/class/hwmon/hwmon1/temp1_input"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                let data = this.text.trim();
                if (!data) {return;}
                data = data.split(", ");
                systemInfo.amdText = Math.round(parseInt(data[0]) / 1000) + "°C";
            }
        }
    }
    function updateMicStatus() {
        micStatusProcess.running = true
    }
    Process {
        id: micStatusProcess
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SOURCE@"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                let data = this.text.trim();
                if (!data) return;
                if (data.includes("[MUTED]")) {
                    systemInfo.micText = "";
                    systemInfo.micIcon = ""
                    systemInfo.micIconColor = Theme.textOff
                    return;
                }
                let volume = Math.round(parseFloat(data.split(":")[1]) * 100)
                systemInfo.micText = volume + '%'
                systemInfo.micIcon = ""
                systemInfo.micIconColor = Theme.text
            }
        }
    }
    function updatePlayStatus() {
        playStatusProcess.running = true
    }
    Process {
        id: playStatusProcess
        running: true
        command: ["playerctl", "status"]
        stdout: StdioCollector {
            onStreamFinished: {
                let data = this.text.trim();
                if (!data) return;
                if (data.includes("Playing")) {
                    systemInfo.playPauseText = "⏸"
                    return;
                } else {
                    systemInfo.playPauseText = "⏵"
                }
            }
        }
    }
    function updateRamStatus() {
        getRamProcess.running = true
    }
    Process {
        id: getRamProcess
        command: ["free", "-h"]
        stdout: StdioCollector {
            onStreamFinished: {
                let data = this.text.trim()
                if (systemInfo.isGb) {
                    if (!data) return;
                    data = data.split('\n')[1].split(/\s+/)
                    systemInfo.ramText = data[2].replace("Gi", '')+'/'+data[1]
                } else {
                    data = data.split('\n')[1].split(/\s+/)
                    systemInfo.ramText = Math.round(parseFloat(data[2].replace(',','.').replace("Gi", '')) / parseFloat(data[1].replace(',','.').replace("Gi", '')) * 100) + '%'
                }
            }
        }
    }
    function updateSoundStatus() {
        soundStatusProcess.running = true
    }
    Process {
        id: soundStatusProcess
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                let data = this.text.trim();
                if (!data) return;
                if (data.includes("[MUTED]")) {
                    systemInfo.soundText = "";
                    systemInfo.soundIcon = ""
                    return;
                }
                let volume = Math.round(parseFloat(data.split(":")[1]) * 100)
                systemInfo.soundText = volume + '%'
                if (volume == 0) {
                    systemInfo.soundIcon = ""
                    systemInfo.soundIconColor = Theme.textOff
                } else {
                    systemInfo.soundIcon = ""
                    systemInfo.soundIconColor = Theme.text
                }
            }
        }
    }
    Timer {
        interval: 1000
        running: !locked
        repeat: true
        onTriggered: {
            cpuTemperProcess.running = true
            nvidiaProcess.running = true
            amdProcess.running = true
            micStatusProcess.running = true
            playStatusProcess.running = true
            getRamProcess.running = true
            soundStatusProcess.running = true
        }
    }
    Timer {
        interval: 1000
        running: locked
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            const now = new Date()
            systemInfo.clockTimeLockText = now.toLocaleTimeString(Qt.locale(), "hh:mm:ss")
            systemInfo.dateLockText = now.toLocaleDateString(Qt.locale(), Locale.LongFormat)
        }
    }
}
