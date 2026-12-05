import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import "org/lamersparky/lamerbridge" as LamerBridge

PlasmoidItem {
    id: root

    implicitWidth: 430
    implicitHeight: 570
    Plasmoid.title: "Lamer AI"
    Plasmoid.icon: "lamer-ai"
    toolTipMainText: "Lamer AI"
    toolTipSubText: "Your local assistant · click to open the studio"

    LamerBridge.LamerBridge {
        id: bridge
    }

    // Explicit compact target. Plasma's default compact item normally does
    // this itself, but we bind directly to PlasmoidItem.expanded here so the
    // click never depends on the global `plasmoid` context object.
    compactRepresentation: Item {
        id: compactButton
        implicitWidth: 42
        implicitHeight: 42
        Layout.minimumWidth: 42
        Layout.minimumHeight: 42
        Layout.preferredWidth: 42
        Layout.preferredHeight: 42

        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.min(24, parent.width, parent.height)
            height: width
            source: "lamer-ai"
        }

        Rectangle {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.rightMargin: 3
            anchors.bottomMargin: 3
            width: 8
            height: 8
            radius: 4
            color: bridge.busy ? "#e2b875" : (bridge.modelReady ? "#6fc5a1" : "#7890a6")
            border.width: 1
            border.color: "#101923"
        }

        MouseArea {
            anchors.fill: parent
            z: 10
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton
            preventStealing: true
            cursorShape: Qt.PointingHandCursor
            Accessible.name: "Open Lamer AI chat"
            onClicked: {
                root.expanded = !root.expanded
                console.info("[Lamer AI] Compact button clicked; expanded=" + root.expanded)
            }
        }
    }

    fullRepresentation: Item {
        id: popup
        implicitWidth: 430
        implicitHeight: 570
        Layout.minimumWidth: 390
        Layout.minimumHeight: 500
        Layout.preferredWidth: 430
        Layout.preferredHeight: 570

        function sendPrompt() {
            const message = promptField.text.trim()
            if (message.length > 0 && bridge.modelReady && !bridge.busy) {
                bridge.sendMessage(message)
                promptField.clear()
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: 18
            color: "#0b121b"
            border.color: "#435466"
            border.width: 1
            clip: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 9

                // Illustrated title band: the existing observatory artwork gives
                // the applet the same visual identity as the full desktop studio.
                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 104
                    Layout.minimumHeight: 104

                    Image {
                        anchors.fill: parent
                        source: "../images/lamer-observatory.jpg"
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: 12
                        color: "#a008111b"
                        border.color: "#806d543b"
                        border.width: 1
                    }
                    Column {
                        anchors.left: parent.left
                        anchors.bottom: parent.bottom
                        anchors.leftMargin: 15
                        anchors.bottomMargin: 13
                        spacing: 3
                        Text {
                            text: "LAMER AI  /  LOCAL STUDIO"
                            color: "#e0bd88"
                            font.pixelSize: 9
                            font.bold: true
                            font.letterSpacing: 1.6
                        }
                        Text {
                            text: "A little space to think bigger."
                            color: "#fff6e9"
                            font.pixelSize: 17
                            font.bold: true
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: bridge.connected ? bridge.status : "CONNECTING TO LAMER AI"
                            color: bridge.busy ? "#e2bd82" : (bridge.modelReady ? "#90d4b0" : "#c2d0df")
                            font.pixelSize: 10
                            font.bold: true
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: bridge.detail
                            color: "#93a8bd"
                            font.pixelSize: 9
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                    }
                    Controls.Button {
                        text: bridge.modelReady ? "STUDIO" : "LOAD MODEL"
                        highlighted: true
                        onClicked: bridge.modelReady ? bridge.showDesktopApp() : bridge.loadModel()
                    }
                }

                Controls.ProgressBar {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 9
                    visible: bridge.busy
                    indeterminate: bridge.progress < 0
                    from: 0
                    to: 100
                    value: bridge.progress < 0 ? 0 : bridge.progress
                    background: Rectangle {
                        radius: 5
                        color: "#192838"
                        border.color: "#3b5368"
                    }
                    contentItem: Item {
                        implicitHeight: 7
                        clip: true
                        Rectangle {
                            width: parent.width * (bridge.progress < 0 ? 0.38 : bridge.progress / 100)
                            height: parent.height
                            radius: 4
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: "#187c87" }
                                GradientStop { position: 0.55; color: "#39b0aa" }
                                GradientStop { position: 1.0; color: "#b3cf9b" }
                            }
                            visible: bridge.progress >= 0
                        }
                        Rectangle {
                            width: parent.width * 0.38
                            height: parent.height
                            radius: 4
                            color: "#56bdb6"
                            opacity: 0.9
                            visible: bridge.progress < 0
                            SequentialAnimation on x {
                                loops: Animation.Infinite
                                NumberAnimation { from: -sweep.width; to: sweep.parent.width; duration: 1250; easing.type: Easing.InOutSine }
                            }
                            id: sweep
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 180
                    radius: 12
                    color: "#101c29"
                    border.color: "#2d4256"

                    Controls.ScrollView {
                        anchors.fill: parent
                        anchors.margins: 9
                        clip: true
                        Controls.TextArea {
                            text: bridge.transcript
                            readOnly: true
                            selectByMouse: true
                            wrapMode: TextEdit.Wrap
                            color: "#e3edf6"
                            selectedTextColor: "#ffffff"
                            selectionColor: "#286d78"
                            font.pixelSize: 11
                            background: null
                            onTextChanged: cursorPosition = length
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: !bridge.modelReady
                    text: "Choose your GGUF model in the full studio once. After that, the brain opens straight into chat."
                    color: "#b5a080"
                    font.pixelSize: 9
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 7
                    Controls.TextField {
                        id: promptField
                        Layout.fillWidth: true
                        enabled: bridge.modelReady && !bridge.busy
                        placeholderText: bridge.modelReady ? "Ask Gemma something…" : "Load a model to start chatting"
                        onAccepted: popup.sendPrompt()
                        color: "#edf3f8"
                        background: Rectangle {
                            radius: 10
                            color: "#142332"
                            border.color: promptField.activeFocus ? "#5fb8b8" : "#3a5267"
                        }
                    }
                    Controls.Button {
                        id: clearChatButton
                        objectName: "clearChatButton"
                        text: "CLEAR CHAT"
                        Accessible.name: "Clear chat history and conversation context"
                        enabled: bridge.connected && !bridge.busy
                        Controls.ToolTip.text: "Clear the transcript and reset the shared conversation context"
                        Controls.ToolTip.visible: hovered
                        onClicked: bridge.clearConversation()
                    }
                    Controls.Button {
                        id: sendButton
                        text: "SEND"
                        highlighted: true
                        enabled: bridge.modelReady && !bridge.busy && promptField.text.trim().length > 0
                        onClicked: popup.sendPrompt()
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: bridge.errorMessage.length > 0
                    text: bridge.errorMessage
                    color: "#f0a29b"
                    font.pixelSize: 9
                    wrapMode: Text.WordWrap
                }

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: "ONE MODEL · ONE CONVERSATION · YOUR MACHINE"
                        color: "#71879b"
                        font.pixelSize: 8
                        font.bold: true
                        font.letterSpacing: 0.7
                    }
                    Controls.ToolButton {
                        text: "OPEN STUDIO"
                        Controls.ToolTip.text: "Open the full Lamer AI studio"
                        Controls.ToolTip.visible: hovered
                        onClicked: bridge.showDesktopApp()
                    }
                }
            }
        }
    }

    onExpandedChanged: {
        console.info("[Lamer AI] Popup expanded state changed: " + root.expanded)
        if (root.expanded)
            bridge.refresh()
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.expanded
        onTriggered: bridge.refresh()
    }
}
