#!/usr/bin/env bash
# Устанавливает Godot 4.6 export templates в ~/.local/share/godot/export_templates/
# Нужен для экспорта (в т.ч. на сервере без GUI), например перед run_web.sh.

set -e
GODOT_VERSION="${GODOT_VERSION:-4.6}"
GODOT_FLAVOR="${GODOT_FLAVOR:-stable}"
TEMPLATES_DIR="${HOME}/.local/share/godot/export_templates"
VERSION_DIR="${GODOT_VERSION}.${GODOT_FLAVOR}"
# GitHub — прямой URL, надёжен. Потом зеркало Godot (может отдавать HTML при редиректе).
TPZ_URLS=(
  "https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_FLAVOR}/Godot_v${GODOT_VERSION}-${GODOT_FLAVOR}_export_templates.tpz"
  "https://downloads.godotengine.org/${GODOT_VERSION}/${GODOT_VERSION}-${GODOT_FLAVOR}/Godot_v${GODOT_VERSION}-${GODOT_FLAVOR}_export_templates.tpz"
  "https://downloads.godotengine.org/${GODOT_VERSION}/${GODOT_VERSION}-${GODOT_FLAVOR}/export_templates.tpz"
)
TMP_DIR="$(mktemp -d)"
TPZ_FILE="$TMP_DIR/export_templates.tpz"
trap 'rm -rf "$TMP_DIR"' EXIT

is_zip() {
  [[ -s "$1" && "$(head -c 2 "$1")" == $'PK' ]]
}

echo "Downloading Godot ${GODOT_VERSION} export templates (~1.2 GB)..."
DOWNLOADED=false
for url in "${TPZ_URLS[@]}"; do
  echo "  Trying: ${url%%/*}/..."
  if (command -v wget &>/dev/null && wget -q --show-progress -O "$TPZ_FILE" "$url") || \
     (command -v curl &>/dev/null && curl -# -L -o "$TPZ_FILE" "$url"); then
    if is_zip "$TPZ_FILE"; then
      DOWNLOADED=true
      break
    fi
    echo "  Получен не zip (возможно HTML). Пробуем следующий URL." >&2
  fi
done
if [[ "$DOWNLOADED" != true ]]; then
  echo "Не удалось скачать валидный архив. Установите wget или curl и проверьте сеть." >&2
  echo "Скачайте вручную с https://github.com/godotengine/godot-builds/releases (Godot_v${GODOT_VERSION}-${GODOT_FLAVOR}_export_templates.tpz)" >&2
  echo "и распакуйте в: $TEMPLATES_DIR/$VERSION_DIR/" >&2
  exit 1
fi

echo "Extracting..."
unzip -q -o "$TPZ_FILE" -d "$TMP_DIR"

mkdir -p "$TEMPLATES_DIR"
if [[ -d "$TMP_DIR/$VERSION_DIR" ]]; then
  cp -r "$TMP_DIR/$VERSION_DIR" "$TEMPLATES_DIR/"
elif [[ -d "$TMP_DIR/templates/$VERSION_DIR" ]]; then
  cp -r "$TMP_DIR/templates/$VERSION_DIR" "$TEMPLATES_DIR/"
else
  # содержимое архива — сразу файлы версии
  cp -r "$TMP_DIR"/* "$TEMPLATES_DIR/" 2>/dev/null || true
  if [[ ! -d "$TEMPLATES_DIR/$VERSION_DIR" ]]; then
    echo "Неожиданная структура архива. Ожидалась папка $VERSION_DIR." >&2
    ls -la "$TMP_DIR" >&2
    exit 1
  fi
fi

echo "Export templates установлены в: $TEMPLATES_DIR/$VERSION_DIR/"
ls "$TEMPLATES_DIR/$VERSION_DIR/" | head -5
echo "..."
