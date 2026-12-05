#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$ROOT/build"
PREFIX="${HOME}/.local"
DATA_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}"
PLASMOID_ID="com.lamersparky.lamerai"
PLASMOID_PACKAGE_DIR="$BUILD_DIR/plasmoid/package"
PLASMOID_DIR="$DATA_HOME/plasma/plasmoids/$PLASMOID_ID"
APP_DIR="$DATA_HOME/applications"
ICON_DIR="$DATA_HOME/icons/hicolor/scalable/apps"
APP_BIN="$PREFIX/bin/lamer-ai"
DESKTOP_FILE="$APP_DIR/lamer-ai.desktop"
DBUS_SERVICE_DIR="$DATA_HOME/dbus-1/services"
DBUS_SERVICE="$DBUS_SERVICE_DIR/org.lamersparky.LamerAI.service"

if [[ "$DATA_HOME" != /* ]]; then
  printf 'XDG_DATA_HOME must be an absolute path: %s\n' "$DATA_HOME" >&2
  exit 1
fi

for tool in cmake pkg-config kpackagetool6; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    printf 'Missing required tool: %s\n' "$tool" >&2
    if [[ "$tool" == "kpackagetool6" ]]; then
      printf 'Install the KDE Frameworks 6 KPackage tools for your distribution.\n' >&2
    fi
    exit 1
  fi
done

if ! pkg-config --exists Qt6Widgets Qt6Network Qt6DBus Qt6Qml Qt6Quick; then
  cat >&2 <<'MSG'
Qt 6 development files were not found (Widgets, Network, DBus, Qml, and Quick are required for Lamer AI and its native Plasma widget).
No installation changes have been made. On Ubuntu, the likely packages are:
  qt6-base-dev qt6-declarative-dev qt6-base-dev-tools cmake build-essential
Install them only if you approve, then rerun install.sh.
MSG
  exit 2
fi

# Build everything before changing the installed application.
cmake -S "$ROOT" -B "$BUILD_DIR" \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="$PREFIX" \
  -DCMAKE_INSTALL_BINDIR=bin \
  -DCMAKE_INSTALL_DATADIR="$DATA_HOME"
cmake --build "$BUILD_DIR" --parallel "$(getconf _NPROCESSORS_ONLN 2>/dev/null || printf '4')"

# Refresh staged QML even when reusing an existing build directory.
install -D -m 0644 "$ROOT/src/plasmoid/main.qml" "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml"
if ! grep -Fq 'Plasmoid.icon: "lamer-ai"' "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml" || \
   ! grep -Eq '^[[:space:]]*compactRepresentation[[:space:]]*:' "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml" || \
   ! grep -Fq 'root.expanded = !root.expanded' "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml" || \
   ! grep -Eq '^[[:space:]]*fullRepresentation[[:space:]]*:' "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml"; then
  printf 'Staged applet must define a compact button that toggles PlasmoidItem.expanded, and a full chat representation.\n' >&2
  exit 11
fi
if grep -Fq 'Plasmoid.activationTogglesExpanded' "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml"; then
  printf 'Staged applet contains an unsupported Plasma property: activationTogglesExpanded.\n' >&2
  exit 16
fi
if ! grep -Fq 'text: "CLEAR CHAT"' "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml" || \
   ! grep -Fq 'bridge.clearConversation()' "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml" || \
   ! grep -Fq 'ClearConversation' "$ROOT/src/assistantdbus.cpp"; then
  printf 'Staged applet is missing the Clear Chat control or its shared D-Bus action.\n' >&2
  exit 17
fi

# Confirm the staged applet is a complete, self-contained Plasma 6 KPackage.
BRIDGE_DIR="$PLASMOID_PACKAGE_DIR/contents/ui/org/lamersparky/lamerbridge"
for required in \
  "$PLASMOID_PACKAGE_DIR/metadata.json" \
  "$PLASMOID_PACKAGE_DIR/contents/ui/main.qml" \
  "$PLASMOID_PACKAGE_DIR/contents/images/lamer-observatory.jpg" \
  "$BRIDGE_DIR/qmldir" \
  "$BRIDGE_DIR/liblamerbridgeplugin.so" \
  "$BRIDGE_DIR/liblamerbridge.so"; do
  if [[ ! -s "$required" ]]; then
    printf 'The built Plasma applet package is incomplete; missing: %s\n' "$required" >&2
    exit 8
  fi
done
if ! grep -Fq 'module org.lamersparky.lamerbridge' "$BRIDGE_DIR/qmldir" || \
   ! grep -Fq 'plugin lamerbridgeplugin' "$BRIDGE_DIR/qmldir"; then
  printf 'The generated QML module descriptor does not name the expected Lamer bridge plugin.\n' >&2
  exit 9
fi
if command -v ldd >/dev/null 2>&1; then
  for library in "$BRIDGE_DIR/liblamerbridgeplugin.so" "$BRIDGE_DIR/liblamerbridge.so"; do
    if ldd "$library" 2>&1 | grep -q 'not found'; then
      printf 'The Plasma bridge has unresolved shared-library dependencies: %s\n' "$library" >&2
      ldd "$library" >&2 || true
      exit 10
    fi
  done
fi

# Install the desktop application, icon, and D-Bus activation service via CMake.
# The Plasmoid itself is deliberately installed by kpackagetool6 below.
cmake --install "$BUILD_DIR"
install -D -m 0644 "$BUILD_DIR/lamer-ai.desktop" "$DESKTOP_FILE"
install -D -m 0644 "$ROOT/resources/brain-circuit.svg" "$ICON_DIR/lamer-ai.svg"
install -D -m 0644 "$BUILD_DIR/org.lamersparky.LamerAI.service" "$DBUS_SERVICE"

if [[ ! -x "$APP_BIN" ]]; then
  printf 'Installation did not produce an executable at %s\n' "$APP_BIN" >&2
  exit 3
fi
for required in "$DESKTOP_FILE" "$ICON_DIR/lamer-ai.svg" "$DBUS_SERVICE"; do
  if [[ ! -s "$required" ]]; then
    printf 'Installation did not produce required file: %s\n' "$required" >&2
    exit 4
  fi
done
if ! grep -Fqx "Exec=\"$APP_BIN\"" "$DESKTOP_FILE" || ! grep -Fqx "TryExec=$APP_BIN" "$DESKTOP_FILE"; then
  printf 'Desktop entry Exec/TryExec does not point to the installed binary: %s\n' "$DESKTOP_FILE" >&2
  exit 6
fi

# Use KDE's KPackage tool so Plasma registers the applet under Plasma/Applet.
# --show detects an existing installation; --upgrade handles updates.
# Force a clean replacement; some KPackage versions leave stale QML on upgrade.
if kpackagetool6 --type Plasma/Applet --show "$PLASMOID_ID" >/dev/null 2>&1; then
  kpackagetool6 --type Plasma/Applet --remove "$PLASMOID_ID" || true
fi
if [[ -d "$PLASMOID_DIR" ]]; then
  rm -rf -- "$PLASMOID_DIR"
fi
kpackagetool6 --type Plasma/Applet --install "$PLASMOID_PACKAGE_DIR"

# Do not report success unless KDE itself can look up the installed applet.
if ! kpackagetool6 --type Plasma/Applet --show "$PLASMOID_ID"; then
  printf 'KDE KPackage could not find %s after installation.\n' "$PLASMOID_ID" >&2
  exit 12
fi
if [[ ! -s "$PLASMOID_DIR/metadata.json" || ! -s "$PLASMOID_DIR/contents/ui/main.qml" ]]; then
  printf 'KPackage reported the applet, but its files are missing from %s\n' "$PLASMOID_DIR" >&2
  exit 13
fi
if ! grep -Fq 'Plasmoid.icon: "lamer-ai"' "$PLASMOID_DIR/contents/ui/main.qml" || \
   ! grep -Eq '^[[:space:]]*compactRepresentation[[:space:]]*:' "$PLASMOID_DIR/contents/ui/main.qml" || \
   ! grep -Fq 'root.expanded = !root.expanded' "$PLASMOID_DIR/contents/ui/main.qml" || \
   ! grep -Eq '^[[:space:]]*fullRepresentation[[:space:]]*:' "$PLASMOID_DIR/contents/ui/main.qml"; then
  printf 'Installed applet is missing its explicit compact click target or full chat representation.\n' >&2
  exit 15
fi
if command -v ldd >/dev/null 2>&1; then
  for library in \
    "$PLASMOID_DIR/contents/ui/org/lamersparky/lamerbridge/liblamerbridgeplugin.so" \
    "$PLASMOID_DIR/contents/ui/org/lamersparky/lamerbridge/liblamerbridge.so"; do
    if ldd "$library" 2>&1 | grep -q 'not found'; then
      printf 'The installed Plasma bridge cannot resolve a shared library: %s\n' "$library" >&2
      ldd "$library" >&2 || true
      exit 14
    fi
  done
fi

if command -v desktop-file-validate >/dev/null 2>&1; then
  desktop-file-validate "$DESKTOP_FILE"
fi

# Also create a conventional desktop shortcut when the user's Desktop folder exists.
DESKTOP_DIR=""
if command -v xdg-user-dir >/dev/null 2>&1; then
  DESKTOP_DIR="$(xdg-user-dir DESKTOP 2>/dev/null || true)"
fi
if [[ -z "$DESKTOP_DIR" ]]; then
  DESKTOP_DIR="$HOME/Desktop"
fi
if [[ -d "$DESKTOP_DIR" ]]; then
  DESKTOP_SHORTCUT="$DESKTOP_DIR/Lamer AI.desktop"
  install -m 0755 "$DESKTOP_FILE" "$DESKTOP_SHORTCUT"
  if command -v gio >/dev/null 2>&1; then
    gio set "$DESKTOP_SHORTCUT" metadata::trusted true >/dev/null 2>&1 || true
  fi
  printf 'Created desktop shortcut: %s\n' "$DESKTOP_SHORTCUT"
fi

# Refresh D-Bus activation and KDE's service cache.
if command -v dbus-send >/dev/null 2>&1; then
  dbus-send --session --type=method_call --dest=org.freedesktop.DBus \
    /org/freedesktop/DBus org.freedesktop.DBus.ReloadConfig >/dev/null 2>&1 || true
fi
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database "$APP_DIR" >/dev/null 2>&1 || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -f -t "$DATA_HOME/icons/hicolor" >/dev/null 2>&1 || true
fi
if command -v kbuildsycoca6 >/dev/null 2>&1; then
  kbuildsycoca6 --noincremental >/dev/null 2>&1 || true
fi

# Make a standalone Plasma package archive for the Add Widgets / Install from File UI.
PLASMOID_ARCHIVE="$BUILD_DIR/LamerAI-0.7.7.plasmoid"
(
  cd "$PLASMOID_PACKAGE_DIR"
  cmake -E tar cf "$PLASMOID_ARCHIVE" --format=zip .
)

printf '\nLamer AI 0.7.7 installed.\n'
printf 'Desktop application: %s\n' "$APP_BIN"
printf 'Plasma applet ID: %s\n' "$PLASMOID_ID"
printf 'Plasma applet directory: %s\n' "$PLASMOID_DIR"
printf 'Standalone widget package: %s\n' "$PLASMOID_ARCHIVE"
printf 'KPackage registration: VERIFIED\n'
printf 'Open Add Widgets and search for: Lamer AI\n'
