#!/bin/bash
# Copia la app a Application Support, instala las dependencias y la deja arrancando al iniciar sesión.
# Se ejecuta desde ahí y no desde esta carpeta: macOS bloquea a los procesos en segundo plano
# leer discos externos y Documentos, y esta carpeta puede estar en uno.
set -euo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/Library/Application Support/bateria-perifericos"
LABEL="com.bateria.perifericos"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

[ "$(uname)" = "Darwin" ] || { echo "Solo funciona en macOS." >&2; exit 1; }
command -v python3 >/dev/null || { echo "Falta python3. Instala las Xcode Command Line Tools: xcode-select --install" >&2; exit 1; }

mkdir -p "$APP"
cp "$DIR/bateria" "$DIR/bateria_menu.py" "$DIR/panel.html" "$DIR/requirements.txt" "$APP/"
python3 -m venv "$APP/.venv"
"$APP/.venv/bin/pip" install -q -U pip
"$APP/.venv/bin/pip" install -q -r "$APP/requirements.txt"

mkdir -p "$HOME/Library/LaunchAgents"
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>$LABEL</string>
    <key>ProgramArguments</key>
    <array><string>$APP/.venv/bin/python</string><string>$APP/bateria_menu.py</string></array>
    <key>RunAtLoad</key><true/>
    <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
    <key>StandardErrorPath</key><string>$HOME/.bateria-perifericos.log</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
echo "Listo. El icono de batería aparece en la barra de menú."
echo "Si el teclado 2.4G no responde: Ajustes del Sistema > Privacidad y seguridad > Monitoreo de entrada, y añade $APP/.venv/bin/python"
