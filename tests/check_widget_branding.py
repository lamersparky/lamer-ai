#!/usr/bin/env python3
"""Regression checks for the LAMER-AI Plasma widget banner branding."""
from pathlib import Path
import re

qml = (Path(__file__).resolve().parents[1] / "src/plasmoid/main.qml").read_text(encoding="utf-8")
brand_match = re.search(
    r'text: "LAMER-AI"\s+color: "#[0-9a-fA-F]{6}"\s+font\.pixelSize: (\d+)',
    qml,
)
brand_size = int(brand_match.group(1)) if brand_match else 0
checks = {
    "Plasma applet title uses the LAMER-AI brand": 'Plasmoid.title: "LAMER-AI"' in qml,
    "widget tooltip uses the LAMER-AI brand": 'toolTipMainText: "LAMER-AI"' in qml,
    "banner displays LAMER-AI above the existing tagline":
        'text: "LAMER-AI"' in qml and 'text: "A little space to think bigger"' in qml,
    "banner brand is displayed at a readable enlarged size (16 px or larger)": brand_size >= 16,
}
for label, passed in checks.items():
    if not passed:
        raise SystemExit(f"FAIL {label}")
    print(f"PASS {label}")
print("All widget branding regression checks passed.")
