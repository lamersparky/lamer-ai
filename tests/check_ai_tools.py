#!/usr/bin/env python3
"""Dependency-free static regression checks for the native AI tools."""
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]

def read(relative: str) -> str:
    path = ROOT / relative
    if not path.is_file():
        raise AssertionError(f"missing required file: {relative}")
    return path.read_text(encoding="utf-8")

def check(label: str, condition: bool) -> None:
    if not condition:
        raise AssertionError(label)
    print(f"PASS {label}")

manager_h = read("src/plugins/aitoolsmanager.h")
manager_cpp = read("src/plugins/aitoolsmanager.cpp")
app_h = read("src/assistantpopup.h")
app_cpp = read("src/assistantpopup.cpp")
dbus_h = read("src/assistantdbus.h")
dbus_cpp = read("src/assistantdbus.cpp")
bridge_h = read("src/plasmoid/lamerbridge.h")
bridge_cpp = read("src/plasmoid/lamerbridge.cpp")
qml = read("src/plasmoid/main.qml")
cmake = read("CMakeLists.txt")
installer = read("install.sh")

check("tool manager is part of the build", "src/plugins/aitoolsmanager.cpp" in cmake and "aitoolsmanager.h" in cmake)
check("four registered tools exist", all(name in manager_cpp for name in (
    "save_text_to_file", "list_source_files", "read_source_file", "search_source_code")))
check("model receives structured tool protocol", "<lamer_tool_call>" in manager_cpp and "systemPrompt()" in app_cpp)
check("only registered and enabled tools execute", "isToolEnabled(tool)" in manager_cpp)
check("source path traversal is rejected", "pathIsInside" in manager_cpp and "outside the configured source project folder" in manager_cpp)
check("source symlink escape is rejected", "resolves through a link outside" in manager_cpp and "QDir::NoSymLinks" in manager_cpp)
check("source reader enforces excluded paths and extension filters", "inside an excluded project directory" in manager_cpp and "extension is not allowed" in manager_cpp)
check("source scanner skips special and unreadable files", "!entry.isFile() || !entry.isReadable()" in manager_cpp)
check("source reader has file and total byte limits", "maximumSourceFileBytes()" in manager_cpp and "maximumSourceTotalBytes()" in manager_cpp)
check("binary source files are rejected", "isTextFile" in manager_cpp and "appears to be binary" in manager_cpp)
check("writer enforces a configured output size", "maximumSaveBytes()" in manager_cpp)
check("writer protects symbolic-link destinations", "Refusing to replace a symbolic link" in manager_cpp)
check("writer refuses special filesystem paths", "not a regular file" in manager_cpp)
check("writer uses atomic save and verifies bytes", "QSaveFile" in manager_cpp and "setDirectWriteFallback(false)" in manager_cpp and "saved != utf8" in manager_cpp)
check("writer supports optional parent directory creation", "createMissingDirectories()" in manager_cpp and "QDir().mkpath" in manager_cpp)
check("overwrite and preview approval are configurable", "confirmOverwrite()" in manager_cpp and "previewBeforeSave()" in manager_cpp and "needsApproval" in manager_cpp)
check("approved save revalidates destination after preview", "approvalPreview->destinationExisted" in manager_cpp and "destination changed after the preview" in manager_cpp and "execute(request, true, &approvalPreview)" in app_cpp)
check("chat caps tool operations per message", "toolRoundTripCount_ >= 4" in app_cpp)
check("chat prompts the user before saving", "Approve Save" in app_cpp and "QDialogButtonBox::Cancel" in app_cpp)
check("desktop has a tool selection menu", 'QStringLiteral("+ Tools")' in app_cpp and "toolsMenu_" in app_cpp)
check("reusable prompt selector is removed from Chat", "chatPromptModules_" not in app_cpp and "chatPromptLabel_" not in app_cpp)
check("reusable prompt selectors exist only in plugin workflows", app_cpp.count("populatePromptModuleSelector(") == 3 and "populatePromptModuleSelector(scannerPromptModules_" in app_cpp and "populatePromptModuleSelector(willPromptModules_" in app_cpp)
main_cpp = read("src/main.cpp")
check("native platform dialogs are disabled before QApplication construction", 
      main_cpp.index("QApplication::setAttribute(Qt::AA_DontUseNativeDialogs") < main_cpp.index("QApplication app(argc, argv)"))
check("all file and folder selectors use the shared async helper", app_cpp.count("showNonNativeFileDialog(") == 12)
check("file dialogs use Qt Widgets UI without a nested event loop", 
      "QFileDialog::DontUseNativeDialog" in app_cpp and "dialog->open();" in app_cpp and "dialog->exec()" not in app_cpp)
check("file dialogs are released after accept or cancel", 
      "&QDialog::finished, dialog, &QObject::deleteLater" in app_cpp)
check("static native file-dialog convenience APIs are absent", all(api not in app_cpp for api in (
      "QFileDialog::getOpenFileName", "QFileDialog::getSaveFileName", "QFileDialog::getExistingDirectory")))
check("AI Tools settings use compact two-column cards", "QGridLayout" in app_cpp and "toolCards->addWidget(saveToolGroup, 0, 0)" in app_cpp and "toolCards->addWidget(sourceToolGroup, 0, 1)" in app_cpp)
check("installer does not create a Desktop shortcut", "DESKTOP_SHORTCUT" not in installer and "Created desktop shortcut" not in installer and "No Desktop shortcut is created" in installer)
check("desktop exposes configuration for both tools", "SAVE TEXT TO FILE" in app_cpp and "SOURCE CODE READER" in app_cpp)
check("AI Tools has its own main-form page instead of a plugin workflow",
      "toolsPage_ = new QWidget(pageStack_)" in app_cpp
      and "toolsScroll->setWidget(aiToolsPanel)" in app_cpp
      and "toolsPageLayout->addWidget(toolsScroll, 1)" in app_cpp
      and "pluginWorkflowStack_->addWidget(aiToolsPanel)" not in app_cpp
      and 'pluginSelector_->addItem(QStringLiteral("AI Tools"))' not in app_cpp)
check("dedicated Tools navigation sits between Plugins and About",
      "sidebarLayout->addWidget(pluginsButton_);\n    sidebarLayout->addWidget(toolsSectionButton_);\n    sidebarLayout->addWidget(aboutButton_);" in app_cpp
      and "&AssistantPopup::toggleToolsPage" in app_cpp
      and "pageStack_->addWidget(toolsPage_)" in app_cpp)
check("source root accepts home-shortcut paths", 'normalizedSourceRoot.startsWith(QStringLiteral("~/"))' in app_cpp)
check("path fields have filesystem completion", "QFileSystemModel" in app_cpp and "installPathCompleter" in app_cpp)
check("D-Bus exposes tool enablement", "SetToolEnabled" in dbus_h and "SetToolEnabled" in dbus_cpp)
check("widget bridge stores selected tools", "enabledTools" in bridge_h and "SetToolEnabled" in bridge_cpp)
check("widget has a plus menu for all four tools", 'text: "+"' in qml and all(name in qml for name in (
    "Save Text to File", "List Source Files", "Read Source File", "Search Source Code")))
check("widget multiline input and scroll fix remain", "Controls.ScrollView" in qml and "Controls.TextArea" in qml and "ShiftModifier" in qml)
check("installer validates the native tool system", "exit 32" in installer and "aitoolsmanager.cpp" in installer)
print("All AI tool static regression checks passed.")
