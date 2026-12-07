#!/usr/bin/env python3
"""Verify the desktop chat follows newly appended messages after layout settles."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
cpp = (ROOT / "src/assistantpopup.cpp").read_text(encoding="utf-8")

start = cpp.index("// Always follow the newly inserted message")
end = cpp.index("++transcriptRevision_", start)
scroll_code = cpp[start:end]
row_start = cpp.index("auto *transcriptScrollRow = new QHBoxLayout;")
row_end = cpp.index("chatLayout->addLayout(transcriptScrollRow);", row_start)
scroll_row = cpp[row_start:row_end]

checks = {
    "every appended message schedules a bottom scroll":
        "verticalScrollBar()->setValue(transcript->verticalScrollBar()->maximum())" in scroll_code,
    "layout gets a second one-shot bottom correction":
        "QTimer::singleShot(70" in scroll_code,
    "scroll correction is guarded by a live transcript pointer":
        "QPointer<QTextBrowser> transcript = chatView_" in scroll_code
        and "if (!transcript)" in scroll_code,
    "desktop down-arrow is left-aligned before the context caption row":
        "transcriptScrollRow->addWidget(scrollToBottomButton);" in scroll_row
        and "transcriptScrollRow->addStretch(1);" in scroll_row,
    "desktop force-unload uses the icon-only nuke graphic":
        ':/icons/icon-nuke.svg' in cpp
        and 'QStringLiteral("Force unload")' not in cpp,
    "desktop model unload uses the transparent eject glyph":
        ':/icons/icon-eject.svg' in cpp
        and 'button->setText(QString());' in cpp,
}

for label, passed in checks.items():
    if not passed:
        raise SystemExit(f"FAIL {label}")
    print(f"PASS {label}")
print("All desktop auto-scroll regression checks passed.")
