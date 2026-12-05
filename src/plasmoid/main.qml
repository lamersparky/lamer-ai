import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import "org/lamersparky/lamerbridge" as LamerBridge

PlasmoidItem {
    id: root

    implicitWidth: 460
    implicitHeight: 620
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
            width: Math.min(28, parent.width - 6, parent.height - 6)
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
            // Keep the normal desktop arrow over the panel icon.
            cursorShape: Qt.ArrowCursor
            Accessible.name: "Open Lamer AI chat"
            onClicked: {
                root.expanded = !root.expanded
                console.info("[Lamer AI] Compact button clicked; expanded=" + root.expanded)
            }
        }
    }

    fullRepresentation: Item {
        id: popup
        implicitWidth: 460
        implicitHeight: 620
        Layout.minimumWidth: 410
        Layout.minimumHeight: 540
        Layout.preferredWidth: 460
        Layout.preferredHeight: 620
        property bool aboutVisible: false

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
                            text: "LAMER AI  /  LOCAL ASSISTANT"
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

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 6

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

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 7

                        Controls.ComboBox {
                            id: modelSelector
                            Layout.fillWidth: true
                            Layout.minimumWidth: 140
                            Layout.preferredHeight: 36
                            model: bridge.modelNames
                            currentIndex: bridge.modelPaths.indexOf(bridge.selectedModelPath)
                            displayText: currentIndex >= 0 ? currentText
                                : (bridge.modelNames.length > 0 ? "SELECT A GGUF MODEL" : "NO GGUF MODELS FOUND")
                            enabled: bridge.connected && !bridge.busy && !bridge.modelReady && !bridge.modelSelectionPending && bridge.modelNames.length > 0
                            font.pixelSize: 10
                            Controls.ToolTip.text: bridge.modelReady
                                ? "Unload the current model before selecting another GGUF model"
                                : "Choose a local GGUF model from ~/AI/models"
                            Controls.ToolTip.visible: hovered
                            onActivated: function(index) {
                                if (index >= 0 && index < bridge.modelPaths.length)
                                    bridge.selectModel(bridge.modelPaths[index])
                            }
                        }

                        Controls.Button {
                            text: bridge.modelReady ? "UNLOAD" : "LOAD"
                            Layout.minimumWidth: 76
                            Layout.preferredWidth: 82
                            highlighted: !bridge.modelReady
                            enabled: !bridge.busy && !bridge.modelSelectionPending && (bridge.modelReady || bridge.selectedModelPath.length > 0)
                            Controls.ToolTip.text: bridge.modelReady
                                ? "Gracefully unload the shared model and release its memory"
                                : "Load the selected GGUF model"
                            Controls.ToolTip.visible: hovered
                            onClicked: bridge.modelReady ? bridge.unloadModel() : bridge.loadModel()
                        }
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

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    visible: bridge.pluginActive

                    Text {
                        Layout.fillWidth: true
                        text: bridge.task.toUpperCase()
                        color: "#d8e6f0"
                        font.pixelSize: 9
                        font.bold: true
                        font.letterSpacing: 0.8
                        elide: Text.ElideRight
                    }
                    Controls.Button {
                        text: bridge.pluginPaused ? "RESUME" : "PAUSE"
                        Layout.minimumWidth: 76
                        Layout.preferredWidth: 84
                        highlighted: bridge.pluginPaused
                        enabled: bridge.pluginCanPause
                        onClicked: bridge.pauseResumePlugin()
                        Controls.ToolTip.text: bridge.pluginPaused
                            ? "Resume the plugin from its next section or batch"
                            : "Pause after the current model response is saved"
                        Controls.ToolTip.visible: hovered
                    }
                    Controls.Button {
                        text: bridge.pluginStopping ? "CANCELLING…" : "CANCEL"
                        Layout.minimumWidth: 76
                        Layout.preferredWidth: 84
                        enabled: bridge.pluginCanCancel
                        onClicked: bridge.cancelPlugin()
                        Controls.ToolTip.text: "Stop after the current section or story is saved; completed output is preserved"
                        Controls.ToolTip.visible: hovered
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 180
                    radius: 12
                    color: "#101c29"
                    border.color: "#2d4256"

                    Flickable {
                        id: transcriptFlick
                        anchors.fill: parent
                        anchors.leftMargin: 9
                        anchors.topMargin: 9
                        anchors.bottomMargin: 9
                        anchors.rightMargin: 17
                        clip: true
                        LayoutMirroring.enabled: false
                        flickableDirection: Flickable.VerticalFlick
                        boundsBehavior: Flickable.StopAtBounds
                        property bool followOutput: true
                        property bool restoringTranscriptPosition: false
                        property real savedContentY: 0

                        function replaceTranscript(html) {
                            const previousY = savedContentY
                            const shouldFollow = followOutput
                            restoringTranscriptPosition = true
                            transcriptArea.text = html
                            Qt.callLater(function() {
                                const maximumY = Math.max(0, contentHeight - height)
                                contentY = shouldFollow ? maximumY : Math.min(previousY, maximumY)
                                savedContentY = contentY
                                restoringTranscriptPosition = false
                                followOutput = shouldFollow
                            })
                        }

                        onContentYChanged: {
                            if (!restoringTranscriptPosition) {
                                savedContentY = contentY
                                followOutput = contentY + height >= contentHeight - 3
                            }
                        }

                        Component.onCompleted: replaceTranscript(bridge.transcriptHtml)

                        Controls.ScrollBar.vertical: Controls.ScrollBar {
                            id: transcriptScrollBar
                            parent: transcriptFlick.parent
                            anchors.top: transcriptFlick.top
                            anchors.left: transcriptFlick.right
                            anchors.bottom: transcriptFlick.bottom
                            policy: Controls.ScrollBar.AsNeeded
                            width: 8
                        }

                        Controls.TextArea.flickable: Controls.TextArea {
                            id: transcriptArea
                            text: ""
                            textFormat: TextEdit.RichText
                            readOnly: true
                            selectByMouse: true
                            wrapMode: TextEdit.Wrap
                            color: "#e3edf6"
                            selectedTextColor: "#ffffff"
                            selectionColor: "#286d78"
                            font.pixelSize: 11
                            background: null

                        }
                    }

                    Connections {
                        target: bridge
                        function onTranscriptHtmlChanged() {
                            transcriptFlick.replaceTranscript(bridge.transcriptHtml)
                        }
                    }
                }

                Text {
                    Layout.fillWidth: true
                    visible: !bridge.modelReady && bridge.modelNames.length === 0
                    text: "No GGUF models found in ~/AI/models. Use OPEN STUDIO below to browse for a model."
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
                        Layout.minimumWidth: 120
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
                        Layout.minimumWidth: 96
                        Layout.preferredWidth: 104
                        Accessible.name: "Clear chat history and conversation context"
                        enabled: bridge.connected && !bridge.busy
                        Controls.ToolTip.text: "Clear the transcript and reset the shared conversation context"
                        Controls.ToolTip.visible: hovered
                        onClicked: bridge.clearConversation()
                    }
                    Controls.Button {
                        id: sendButton
                        text: "SEND"
                        Layout.minimumWidth: 68
                        Layout.preferredWidth: 72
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
                        text: "ABOUT / LICENSE"
                        Accessible.name: "Open the widget About page and complete MIT license"
                        Controls.ToolTip.text: "Widget version, project information, and the complete MIT license"
                        Controls.ToolTip.visible: hovered
                        onClicked: popup.aboutVisible = true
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

        // Keep the widget's About and license surface inside the applet itself.
        // The previous nested popup depended on an overlay that is not reliably
        // available in Plasma's applet host.
        Rectangle {
            id: aboutPanel
            anchors.fill: parent
            z: 100
            visible: popup.aboutVisible
            radius: 16
            color: "#0b121b"
            border.color: "#7790a6"
            border.width: 1

            readonly property string mitLicenseText: [
                "MIT License",
                "",
                "Copyright (c) 2026 Steven Christopher Lamer",
                "",
                "Permission is hereby granted, free of charge, to any person obtaining a copy",
                "of this software and associated documentation files (the \"Software\"), to deal",
                "in the Software without restriction, including without limitation the rights",
                "to use, copy, modify, merge, publish, distribute, sublicense, and/or sell",
                "copies of the Software, and to permit persons to whom the Software is",
                "furnished to do so, subject to the following conditions:",
                "",
                "The above copyright notice and this permission notice shall be included in all",
                "copies or substantial portions of the Software.",
                "",
                "THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR",
                "IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,",
                "FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE",
                "AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER",
                "LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,",
                "OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE",
                "SOFTWARE."
            ].join("\n")

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 15
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: "ABOUT LAMER AI"
                        color: "#f0d5ad"
                        font.pixelSize: 15
                        font.bold: true
                    }
                    Controls.Button {
                        text: "CLOSE"
                        onClicked: popup.aboutVisible = false
                    }
                }

                Text {
                    Layout.fillWidth: true
                    text: "Version 0.7.10 · Plasma widget"
                    color: "#e1eaf2"
                    font.pixelSize: 11
                    font.bold: true
                    wrapMode: Text.WordWrap
                }

                Text {
                    Layout.fillWidth: true
                    text: "Project: https://lamersparky.github.io/let-there-be-source/"
                    color: "#82c8c7"
                    font.pixelSize: 9
                    wrapMode: Text.WrapAnywhere
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: "#34495c"
                }

                Text {
                    Layout.fillWidth: true
                    text: "MIT LICENSE · COMPLETE TERMS"
                    color: "#e0bd88"
                    font.pixelSize: 11
                    font.bold: true
                    font.letterSpacing: 1.0
                }

                Flickable {
                    id: licenseFlick
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    contentWidth: width
                    contentHeight: licenseText.implicitHeight + 8
                    boundsBehavior: Flickable.StopAtBounds
                    flickableDirection: Flickable.VerticalFlick

                    Text {
                        id: licenseText
                        width: licenseFlick.width - 10
                        text: aboutPanel.mitLicenseText
                        color: "#e0e8f0"
                        font.family: "monospace"
                        font.pixelSize: 9
                        wrapMode: Text.WordWrap
                    }

                    Controls.ScrollBar.vertical: Controls.ScrollBar {
                        policy: Controls.ScrollBar.AsNeeded
                    }
                }
            }
        }
    }

    onExpandedChanged: {
        console.info("[Lamer AI] Popup expanded state changed: " + root.expanded)
        if (root.expanded)
            bridge.refresh()
        else
            popup.aboutVisible = false
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.expanded
        onTriggered: bridge.refresh()
    }
}
