#!/usr/bin/env bash
# Экспорт Godot-клиента в Web и запуск в браузере.
# Требует: Godot 4.x в PATH, установленные export templates для Web.

set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"
BUILD_DIR="build/web"
PORT="${PORT:-9000}"
mkdir -p "$BUILD_DIR"

# Godot: по умолчанию из корня репо (рядом с client/), затем ~/Godot*, затем PATH
if [[ -z "$GODOT" ]]; then
  for path in "$SCRIPT_DIR"/../Godot*; do
    [[ -x "$path" ]] && GODOT=$path && break
  done
fi
if [[ -z "$GODOT" ]]; then
  for path in ~/Godot*; do
    [[ -x "$path" ]] && GODOT=$path && break
  done
  [[ -z "$GODOT" ]] && command -v godot &>/dev/null && GODOT=godot
fi
if [[ -z "$GODOT" || ! -x "$GODOT" ]]; then
  echo "Godot не найден. Положи бинарь в корень репо или: GODOT=/path/to/Godot ./run_web.sh"
  exit 1
fi

echo "Exporting Web build... (вывод Godot ниже, экспорт может занять 1–2 мин)"
EXPORT_LOG="$(mktemp)"
"$GODOT" --headless --export-release "Web" "$BUILD_DIR/index.html" 2>&1 | tee "$EXPORT_LOG"
EXPORT_EXIT=${PIPESTATUS[0]}
if [[ $EXPORT_EXIT -ne 0 ]]; then
  if grep -q "No export template" "$EXPORT_LOG" 2>/dev/null; then
    echo ""
    echo "Подсказка: установите export templates: ./install_export_templates.sh"
  fi
  rm -f "$EXPORT_LOG"
  exit 1
fi
rm -f "$EXPORT_LOG"

