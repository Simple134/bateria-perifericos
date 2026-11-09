#!/bin/bash
# Quita el inicio automático y la copia instalada. No borra esta carpeta ni el historial.
LABEL="com.bateria.perifericos"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$LABEL.plist"
rm -rf "$HOME/Library/Application Support/bateria-perifericos"
echo "Desinstalado. El historial sigue en ~/.bateria-perifericos (bórralo si no lo quieres)."
