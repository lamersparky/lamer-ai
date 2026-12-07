#!/usr/bin/env python3
"""Verify sprite artwork is packaged and wired into both LAMER-AI interfaces."""
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
qml = (ROOT / "src/plasmoid/main.qml").read_text(encoding="utf-8")
cpp = (ROOT / "src/assistantpopup.cpp").read_text(encoding="utf-8")
qrc = (ROOT / "resources/resources.qrc").read_text(encoding="utf-8")
cmake = (ROOT / "CMakeLists.txt").read_text(encoding="utf-8")
sprite_dir = ROOT / "resources/ui-sprites"

checks = {
    "sprite assets are present": (sprite_dir / "logo.png").is_file()
        and (sprite_dir / "button-load.png").is_file()
        and (sprite_dir / "button-clear.png").is_file()
        and (sprite_dir / "button-send.png").is_file()
        and (sprite_dir / "icon-down-arrow.png").is_file()
        and (sprite_dir / "brand-logo.png").is_file(),
    "Qt resource bundle includes the new logo and action icons": 'prefix="/ui-sprites"' in qrc
        and 'ui-sprites/brand-logo.png' in qrc and 'icon-nuke.svg' in qrc
        and 'icon-eject.svg' in qrc and 'ui-sprites/button-send.png' in qrc,
    "Plasma package copies sprite assets into contents/images": 'contents/images/ui-sprites/${sprite}' in cmake
        and 'foreach(sprite IN LISTS LAMER_AI_UI_SPRITES)' in cmake,
    "widget chat controls use supplied action button graphics":
        'button-load.png' in qml and 'button-pause.png' in qml
        and 'button-resume.png' in qml and 'button-cancel.png' in qml
        and 'button-clear.png' in qml and 'button-send.png' in qml,
    "widget plus tools button remains its separate plus glyph":
        'id: toolsButton' in qml and 'text: "+"' in qml,
    "widget Clear and Send artwork uses a smaller footprint":
        qml.count('Layout.preferredWidth: 70') >= 2
        and qml.count('Layout.preferredHeight: 42') >= 2,
    "desktop force-unload is an icon-only nuke action":
        ':/icons/icon-nuke.svg' in cpp and 'setAccessibleName(QStringLiteral("Force unload model"))' in cpp
        and 'QStringLiteral("Force unload")' not in cpp,
    "sidebar uses the generated transparent logo at the existing compact height":
        ':/ui-sprites/brand-logo.png' in cpp and 'setFixedSize(156, 42)' in cpp,
    "sidebar navigation glyphs share one 16px icon size without enlarging labels":
        'const QSize navigationIconSize(16, 16);' in cpp
        and cpp.count('setIconSize(navigationIconSize);') == 5,
    "window minimize control uses the supplied minimize sprite":
        ':/ui-sprites/button-minimize.png' in cpp and 'ui-sprites/button-minimize.png' in qrc,
    "old skull and power sprites are no longer packaged":
        'icon-skull' not in qrc + cmake and 'icon-power' not in qrc + cmake,
    "model unload actions use the eject graphic in both interfaces":
        ':/icons/icon-eject.svg' in cpp and '../images/icon-eject.svg' in qml,
    "desktop clear and send controls use the matching button graphics":
        ':/ui-sprites/button-clear.png' in cpp and ':/ui-sprites/button-send.png' in cpp,
    "desktop automated workflows use pause, resume and stop graphics":
        ':/ui-sprites/button-pause.png' in cpp and ':/ui-sprites/button-resume.png' in cpp
        and ':/ui-sprites/button-stop.png' in cpp,
    "desktop attachment controls use icon-only folder then close then filename":
        ':/ui-sprites/icon-folder.png' in cpp and ':/ui-sprites/button-close.png' in cpp
        and cpp.index('attachmentRow->addWidget(attachFileButton_);')
            < cpp.index('attachmentRow->addWidget(removeAttachmentButton_);')
        and cpp.index('attachmentRow->addWidget(removeAttachmentButton_);')
            < cpp.index('attachmentRow->addWidget(attachedFileLabel_, 1);'),
    "desktop chat includes a left-aligned scroll-to-bottom arrow":
        ':/ui-sprites/icon-down-arrow.png' in cpp
        and 'Scroll chat to the newest message' in cpp
        and 'transcriptScrollRow->addWidget(scrollToBottomButton);' in cpp,
}
for label, passed in checks.items():
    if not passed:
        raise SystemExit(f"FAIL {label}")
    print(f"PASS {label}")
print("All UI sprite integration checks passed.")
