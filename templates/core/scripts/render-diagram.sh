#!/usr/bin/env bash
# agent-kit-core: {{KIT_VERSION}}
# Zero-external-dependency diagram renderer: HTML/SVG -> headless Chrome/Chromium 2x PNG;
# Mermaid (.mmd/.mermaid) -> mmdc; Graphviz (.dot/.gv) -> dot.
set -euo pipefail

INPUT=""
OUTPUT=""
WIDTH=1600
HEIGHT=1100
SCALE=2

usage() {
  cat <<'EOF'
Usage: render-diagram.sh --input <src.html|svg|mmd|dot> --output <dest.png> [options]
  --input PATH     Source diagram file (.html, .htm, .svg, .mmd, .mermaid, .dot, .gv)
  --output PATH    Destination PNG path (e.g. docs/features/FEAT-001-.../diagrams/architecture.png)
  --width PX       Viewport width for HTML/SVG/Mermaid (default: 1600)
  --height PX      Viewport height for HTML/SVG/Mermaid (default: 1100)
  --scale FACTOR   Device scale factor for Retina output (default: 2)
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --input) INPUT="$2"; shift 2 ;;
    --output) OUTPUT="$2"; shift 2 ;;
    --width) WIDTH="$2"; shift 2 ;;
    --height) HEIGHT="$2"; shift 2 ;;
    --scale) SCALE="$2"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -z "$INPUT" ] || [ -z "$OUTPUT" ]; then
  echo "error: --input and --output are required" >&2
  usage >&2
  exit 2
fi
if [ ! -f "$INPUT" ]; then
  echo "error: input file not found: $INPUT" >&2
  exit 1
fi
if ! [[ "$WIDTH" =~ ^[0-9]+$ ]] || ! [[ "$HEIGHT" =~ ^[0-9]+$ ]] || ! [[ "$SCALE" =~ ^[0-9]+$ ]]; then
  echo "error: --width, --height, --scale must be positive integers" >&2
  exit 2
fi

mkdir -p "$(dirname "$OUTPUT")"
ABS_INPUT="$(cd "$(dirname "$INPUT")" && pwd)/$(basename "$INPUT")"
ABS_OUTPUT="$(cd "$(dirname "$OUTPUT")" && pwd)/$(basename "$OUTPUT")"
EXT="${INPUT##*.}"
EXT_LOWER="$(printf '%s' "$EXT" | tr '[:upper:]' '[:lower:]')"

find_chrome() {
  local cand
  for cand in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    "$(command -v google-chrome 2>/dev/null || true)" \
    "$(command -v google-chrome-stable 2>/dev/null || true)" \
    "$(command -v chromium 2>/dev/null || true)" \
    "$(command -v chromium-browser 2>/dev/null || true)" \
    "$(command -v microsoft-edge 2>/dev/null || true)"; do
    if [ -n "$cand" ] && [ -x "$cand" ]; then
      printf '%s\n' "$cand"
      return 0
    fi
  done
  return 1
}

verify_png() {
  python3 -c '
import os, sys
p = sys.argv[1]
if not os.path.isfile(p) or os.path.getsize(p) < 24:
    sys.exit(1)
with open(p, "rb") as f:
    sig = f.read(8)
sys.exit(0 if sig == b"\x89PNG\r\n\x1a\n" else 1)
' "$ABS_OUTPUT"
}

render_via_chrome() {
  local chrome="$1" target_html="$2" target_uri
  target_uri="$(python3 -c 'import pathlib, sys; print(pathlib.Path(sys.argv[1]).as_uri())' "$target_html")"
  rm -f "$ABS_OUTPUT"
  "$chrome" --headless=new --disable-gpu --no-sandbox --hide-scrollbars \
    --force-device-scale-factor="$SCALE" \
    --window-size="${WIDTH},${HEIGHT}" \
    --screenshot="$ABS_OUTPUT" "$target_uri" >/dev/null 2>&1 || \
  "$chrome" --headless --disable-gpu --no-sandbox --hide-scrollbars \
    --force-device-scale-factor="$SCALE" \
    --window-size="${WIDTH},${HEIGHT}" \
    --screenshot="$ABS_OUTPUT" "$target_uri" >/dev/null 2>&1
}

case "$EXT_LOWER" in
  html|htm)
    CHROME_BIN="$(find_chrome || true)"
    if [ -z "$CHROME_BIN" ]; then
      echo "error: 未检测到 Chrome / Chromium / Edge，无法将 HTML 渲染为 PNG。" >&2
      echo "建议：安装 Google Chrome/Chromium，或改用 Mermaid (mmdc) / Graphviz (dot) 源文件。" >&2
      exit 1
    fi
    render_via_chrome "$CHROME_BIN" "$ABS_INPUT"
    ;;
  svg)
    CHROME_BIN="$(find_chrome || true)"
    if [ -n "$CHROME_BIN" ]; then
      TMP_WRAP="$(mktemp "${TMPDIR:-/tmp}/agentkit-svg-wrap.XXXXXX.html")"
      trap 'rm -f "$TMP_WRAP"' EXIT
      python3 -c '
import sys, html
svg = open(sys.argv[1], encoding="utf-8").read()
w, h = sys.argv[2], sys.argv[3]
doc = f"""<!DOCTYPE html><html><head><meta charset="utf-8"><style>
*{{box-sizing:border-box;margin:0;padding:0}}
body{{width:{w}px;height:{h}px;background:#f8fafc;display:flex;align-items:center;justify-content:center;overflow:hidden}}
svg{{max-width:100%;max-height:100%}}
</style></head><body>{svg}</body></html>"""
open(sys.argv[4], "w", encoding="utf-8").write(doc)
' "$ABS_INPUT" "$WIDTH" "$HEIGHT" "$TMP_WRAP"
      render_via_chrome "$CHROME_BIN" "$TMP_WRAP"
      rm -f "$TMP_WRAP"
      trap - EXIT
    elif command -v rsvg-convert >/dev/null 2>&1; then
      rsvg-convert -w "$((WIDTH * SCALE))" "$ABS_INPUT" -o "$ABS_OUTPUT"
    else
      echo "error: 未检测到 Chrome/Chromium 或 rsvg-convert，无法渲染 SVG 到 PNG。" >&2
      exit 1
    fi
    ;;
  mmd|mermaid)
    if ! command -v mmdc >/dev/null 2>&1; then
      echo "error: 未检测到 mmdc（Mermaid CLI），无法渲染 .${EXT_LOWER} 文件。" >&2
      echo "建议：安装 @mermaid-js/mermaid-cli，或改用 HTML/SVG 配合本机 Chrome 渲染。" >&2
      exit 1
    fi
    rm -f "$ABS_OUTPUT"
    mmdc -i "$ABS_INPUT" -o "$ABS_OUTPUT" -w "$WIDTH" -H "$HEIGHT" -s "$SCALE" -b "#f8fafc"
    ;;
  dot|gv)
    if ! command -v dot >/dev/null 2>&1; then
      echo "error: 未检测到 Graphviz (dot)，无法渲染 .${EXT_LOWER} 文件。" >&2
      echo "建议：brew install graphviz 或 apt-get install graphviz。" >&2
      exit 1
    fi
    rm -f "$ABS_OUTPUT"
    dot -Tpng "-Gdpi=$((96 * SCALE))" "$ABS_INPUT" -o "$ABS_OUTPUT"
    ;;
  *)
    echo "error: 不支持的输入扩展名：.${EXT_LOWER}（支持 html/htm/svg/mmd/mermaid/dot/gv）" >&2
    exit 2
    ;;
esac

if ! verify_png; then
  rm -f "$ABS_OUTPUT"
  echo "error: 渲染产物校验失败（文件为空或非有效 PNG）：${OUTPUT}" >&2
  exit 1
fi

echo "render ok -> ${OUTPUT} ($(wc -c < "$ABS_OUTPUT" | tr -d ' ') bytes)"
