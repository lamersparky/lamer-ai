# Lamer AI 0.7.10

A local AI assistant for **KDE Plasma 6**, with a native panel widget, a full desktop studio, and text-processing plugins. Lamer AI runs models through your own `llama-server`; it does not bundle models or send prompts to a hosted AI service.

Project site: <https://lamersparky.github.io/let-there-be-source/>

## Highlights

- **Native Plasma 6 panel widget.** Add the Lamer AI brain icon to a panel. Clicking it opens a compact chat popup anchored to the panel.
- **One backend, one conversation.** The widget and full studio communicate with the same application process over the session D-Bus. They share the selected model, chat transcript, and conversation context; opening the widget does not start a second model server.
- **Model selection in the widget.** Choose a GGUF model from the widget dropdown and press `LOAD` to start it. The list is shared with the desktop studio and is populated from `~/AI/models`. Use `UNLOAD` before selecting a different model; unloading is disabled during a reply or plugin task.
- **Plugin controls in the widget.** While KJV Scanner or Will Storyteller is running, the panel displays its progress bar with `PAUSE` / `RESUME` and `CANCEL` controls. Pause takes effect after the current model response is saved. Cancel stops after the current section or story is saved, preserving completed output.
- **Plain-text chat input.** Both the desktop prompt editor and the widget prompt field accept plain text only, with no rich-text formatting toolbar or prompt formatting controls. The widget keeps the bold `YOU` and `GEMMA` speaker labels in its read-only transcript; those are display formatting, not prompt formatting.
- **Clear Chat in the widget.** The `CLEAR CHAT` button clears the visible transcript and resets the shared conversation context. It is unavailable while a reply, model startup, or plugin task is active.
- **No duplicate panel/task entry for the widget service.** The background D-Bus process does not create an extra notification-area icon. The desktop studio uses a Qt tool window, while the Plasma applet is the persistent panel entry point.
- **Local GGUF chat.** Load a model with `llama-server`, send messages, and attach small text files.
- **KJV Scanner.** Process a text source in sections, apply transformation instructions, and save results progressively. It includes configurable request spacing, manual pause/resume, and optional work/rest cycles. A rest cycle waits for the current section to finish and save before pausing.
- **Will Storyteller.** Process naturally sorted `hathwisdom*.txt` source files in batches and append completed stories to an output file. Request spacing, pause/resume, and scheduled work/rest cycles are available; a scheduled rest begins after the current story is saved.
- **KJV document splitter.** Split UTF-8 text into numbered parts without dividing words. Optional subfolder grouping is supported, and existing output files are not overwritten.
- **Progress and system status.** The widget and desktop studio show task status and progress where available. The desktop studio also reports CPU temperature and memory telemetry when Linux exposes the relevant sensors.
- **Separate About pages with license access.** The desktop studio and the Plasma widget each expose their own About surface. The widget's `ABOUT / LICENSE` panel displays version 0.7.10, the project site, and the complete MIT License text directly inside the widget.
- **Reusable prompt modules.** Use the same prompt-module format in Chat, KJV Scanner, and Will Storyteller.

## Requirements

### Desktop and build requirements

- Linux with **KDE Plasma 6**.
- **Qt 6.7 or newer**, with Core, Gui, Widgets, Network, DBus, Qml, and Quick development components.
- CMake 3.21 or newer.
- A C++17 compiler and `pkg-config`.
- `kpackagetool6`, used by the installer to register the Plasma applet as a Plasma/KPackage component.
- A working session D-Bus, normally provided by the KDE desktop session.

On current Ubuntu/Kubuntu systems, the common build prerequisites can be installed with:

```bash
sudo apt update
sudo apt install build-essential cmake pkg-config qt6-base-dev qt6-declarative-dev kpackagetool6
```

The packages supplied by a distribution can vary. Check that the installed Qt development version is at least 6.7. `KF6 GlobalAccel` development files are optional; when found by CMake, they enable the desktop-wide quick-access shortcut.

### Model runtime requirements

Lamer AI needs an executable `llama-server` and at least one local `.gguf` model. Neither is included in this archive.

The application searches common `llama.cpp` build locations, `/usr/local/bin`, `/usr/bin`, and the current `PATH`. To point it at a different executable, set `LAMER_AI_SERVER` to the full executable path before starting Lamer AI.

GGUF files placed in `~/AI/models/` are listed automatically in both the widget and the desktop studio. You can also browse to a model file from the desktop studio; once added to the shared selector, it is available from the widget.

## Install

1. Extract the source ZIP to a directory in your home folder.
2. Open a terminal in the extracted `lamer-ai-0.7.10` directory.
3. Run the installer:

```bash
chmod +x install.sh uninstall.sh
./install.sh
```

The installer builds the project in the local `build/` directory, then installs the application and KDE integration for the current user. It does not need `sudo` and does not install system-wide.

The installer performs these steps:

1. Checks for CMake, `pkg-config`, `kpackagetool6`, and the required Qt 6 development components.
2. Configures and compiles the desktop application and the QML/D-Bus bridge used by the widget.
3. Stages the complete Plasma applet package, including its QML files, bridge libraries, and artwork.
4. Installs the application executable to `~/.local/bin/lamer-ai`.
5. Installs the KDE application-menu entry, brain-circuit icon, D-Bus activation service, and MIT license under the active XDG data directory (normally `~/.local/share/licenses/lamer-ai/LICENSE`).
6. Registers the applet with `kpackagetool6` as `com.lamersparky.lamerai` and verifies that KDE can look it up.
7. Refreshes KDE's application cache when the relevant cache tools are available.
8. Creates a desktop shortcut when the user's Desktop directory exists.

A standalone Plasma package is also generated at:

```text
build/LamerAI-0.7.10.plasmoid
```

The installer normally registers the widget automatically; you only need the standalone file when installing it manually or moving it to another compatible Plasma 6 system.

## Add the widget to a panel

After `install.sh` completes:

1. Right-click an empty area of the KDE panel.
2. Choose **Enter Edit Mode** (or the equivalent panel-edit option in your Plasma version).
3. Choose **Add Widgets**.
4. Search for **Lamer AI**.
5. Drag the brain icon onto the panel, then leave edit mode.
6. Click the slightly enlarged brain icon to open the chat popup.

The popup is the widget's full representation and stays anchored to the panel. The compact panel icon shows an activity indicator: idle/model state or active work.
The chat transcript follows new replies only while it is already at the bottom. Its scroll position is preserved while the widget refreshes task and model status, so you can read older messages without the view jumping. Return to the bottom to re-enable follow mode. The panel icon keeps the normal arrow cursor when hovered.

The widget's **ABOUT / LICENSE** control opens an About panel inside the applet itself. It shows the widget version and project URL, followed by the complete, independently scrollable MIT License. This is separate from the desktop studio's About page; the widget does not depend on the desktop window to display its license.

### First launch

Choose a GGUF model from the dropdown near the top of the widget, then press **LOAD**. The widget and desktop studio use the same selected model, model process, and conversation history. To change models, first wait until the model is idle and press **UNLOAD**, then select another model and press **LOAD**. Models stored in `~/AI/models/` appear automatically; use the desktop studio to browse for a model in another folder.

### Clear the widget chat

Click **CLEAR CHAT** beside the message field. This clears the displayed transcript and resets the conversation context shared with the desktop studio. The button is disabled while a model is starting, a reply is being generated, or either plugin is processing work, so it cannot interrupt an active task.

### Open the full studio

Use **OPEN STUDIO** at the bottom of the widget to open the desktop window with advanced Chat, KJV Scanner, Will Storyteller, model browsing, and document-splitting controls. Model selection and load/unload are also available directly in the widget.

### Control an active plugin from the panel

When KJV Scanner or Will Storyteller is running, the widget shows the active plugin name, its progress bar, and `PAUSE` / `RESUME` and `CANCEL` buttons. Pausing waits for an in-flight model response to finish and save before the workflow pauses. Cancelling is graceful: the current section or story is allowed to finish, completed output remains saved, and no new section or batch is started. The **OPEN STUDIO** shortcut remains available at the bottom while a plugin is active so you can inspect the detailed workflow there.

### About, license, and model downloads

The desktop studio has its own About page with the project and GGUF catalogue links. The Plasma widget has a separate **ABOUT / LICENSE** panel showing version **0.7.10**, the project site, and the complete MIT License text. The widget license is rendered inside the applet rather than relying on the desktop About page or an external popup overlay.

The project site is `https://lamersparky.github.io/let-there-be-source/`; the GGUF model catalogue is `https://huggingface.co/models?library=gguf`.

## Desktop view modes

The desktop studio provides **Full screen**, **Medium**, and **Micro** modes from the View menu. Micro keeps the chat and core model controls while hiding the dashboard and secondary panels. Switching directly from Full screen to Micro or Medium waits for the window manager to finish restoring the normal window before applying the target size and position; a second selection should not be necessary.

## Main workflows

### Chat

Chat uses the selected local model through `llama-server`. The desktop prompt editor is plain text and supports multiline input; the widget prompt field is plain text as well. Rich text is used only to display formatted chat transcript messages, never as prompt input. Small text attachments are supported; large source documents are better handled by KJV Scanner. The conversation context is bounded to keep requests manageable for local hardware. When supported by the installed `llama-server`, a capped prompt cache reuses the shared conversation prefix on follow-up turns.

### KJV Scanner

Choose a source text file, an output path, and transformation instructions. The scanner processes the source section by section and saves completed output to the chosen file. The request-spacing control adds a delay between completed inference requests. You can pause or stop the workflow. With **Automatic rest cycle** enabled, the scanner finishes and saves its current section before resting, then resumes when the rest duration expires.

The separate KJV document splitter creates numbered `.txt` parts from a source document. It prefers paragraph boundaries, then sentence boundaries, then whitespace. It does not split a word. Enable grouped output to place numbered parts in subfolders.

### Will Storyteller

Choose the source folder containing `hathwisdom*.txt` files and an output file. The plugin processes naturally sorted source files in batches and saves each completed story. You can configure files per request and the pause between requests. Manual pause/resume and scheduled work/rest cycles are supported. When a scheduled rest becomes due during inference, the current story is allowed to finish and save before the rest begins.

### Prompt modules

Prompt modules are optional UTF-8 `.txt` files stored in:

```text
~/.local/share/lamer-ai/prompts/
```

Create this directory if you want to use custom modules. The first line of each module must begin with `#lamer-ai:module` and include the selector name. The remaining lines form the prompt body. For example:

```text
#lamer-ai:module Scientific Comedy
Write with curiosity, clarity, and a dry sense of humor.
```

Modules are read when Lamer AI starts. The installer does not create, seed, or modify the prompt directory.

## Update

Extract the new source release and run its installer:

```bash
./install.sh
```

The installer rebuilds the executable and replaces the registered Plasma package. Your model files, prompt modules, and generated plugin outputs are not part of the source archive and are not overwritten by an update.

## Uninstall

From the extracted source directory, run:

```bash
./uninstall.sh
```

The uninstaller removes the Lamer AI executable, KDE launcher, icon, D-Bus activation file, installed MIT license, desktop shortcut, and Plasma widget package. It deliberately leaves model files, prompt modules, conversations/settings, source documents, generated plugin output, and application logs untouched.

## Source layout

```text
lamer-ai-0.7.10/
├── CMakeLists.txt
├── LICENSE
├── README.md
├── install.sh
├── uninstall.sh
├── packaging/
│   ├── lamer-ai.desktop.in
│   └── dbus/org.lamersparky.LamerAI.service.in
├── resources/
│   ├── brain-circuit.svg
│   ├── lamer-observatory.jpg
│   └── resources.qrc
└── src/
    ├── assistantdbus.cpp/.h
    ├── assistantpopup.cpp/.h
    ├── main.cpp
    ├── plasmoid/
    │   ├── main.qml
    │   ├── metadata.json
    │   └── lamerbridge.cpp/.h
    └── plugins/
        ├── kjvscannerplugin.cpp/.h
        └── willstoryplugin.cpp/.h
```

The `build/` directory is generated by the installer and is intentionally not included in the source ZIP.

## Troubleshooting

- **The installer says `kpackagetool6` is missing:** install the KDE Frameworks 6 KPackage command-line tool from your distribution, then run `./install.sh` again.
- **CMake cannot find Qt 6:** install the Qt 6 base and declarative development packages, and make sure Qt 6.7 or newer is available to CMake and `pkg-config`.
- **The widget does not appear in Add Widgets:** rerun `./install.sh` and confirm that it reaches the `KPackage registration: VERIFIED` message. The package ID is `com.lamersparky.lamerai`.
- **The widget opens but cannot load a model:** select a GGUF model in the widget and press **LOAD**. Make sure `llama-server` is installed and executable. Set `LAMER_AI_SERVER` if the server is outside the standard search paths.
- **The panel icon is not visible after an install/update:** use KDE's Add Widgets search again. If Plasma is holding an old applet instance, remove the old panel widget and add Lamer AI again.

## License

Lamer AI is distributed under the MIT License. See the [`LICENSE`](LICENSE) file for the complete terms. The desktop studio About page and the Plasma widget's separate **ABOUT / LICENSE** panel both identify the license; the widget panel displays the complete license text and application version.

## Notes

- This is a source release; it does not include precompiled binaries, model weights, or `llama-server`.
- The installer validates the package contents and KDE's KPackage registration, but it does not download or configure a model runtime.
