#!/bin/bash
# image_audit.sh — Full image audit combining all tools
# Usage: image_audit.sh <image_path>

set -euo pipefail

IMAGE_PATH="${1:?Usage: image_audit.sh <image_path>}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -f "$IMAGE_PATH" ]; then
    echo "Error: Image not found: $IMAGE_PATH" >&2
    exit 1
fi

ABS_PATH="$(cd "$(dirname "$IMAGE_PATH")" && pwd)/$(basename "$IMAGE_PATH")"

echo "╔══════════════════════════════════════════════════════════╗"
echo "║            COMPREHENSIVE IMAGE AUDIT REPORT             ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""
echo "📄 File: $ABS_PATH"
echo "📅 Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Section 1: File & Technical Info
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "📊 SECTION 1: TECHNICAL PROPERTIES"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
sips -g all "$ABS_PATH" 2>/dev/null || echo "(sips unavailable)"
echo ""

# Section 2: EXIF Metadata
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🏷️  SECTION 2: EXIF / METADATA"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if command -v exiftool &>/dev/null; then
    exiftool -s -G "$ABS_PATH" 2>/dev/null | head -50
else
    echo "(exiftool not installed)"
fi
echo ""

# Section 3: Apple Vision Analysis
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🍎 SECTION 3: APPLE VISION FRAMEWORK ANALYSIS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
VISION_TOOL="${HOME}/.local/bin/vision_tool"
if [ -x "$VISION_TOOL" ]; then
    "$VISION_TOOL" audit "$ABS_PATH" 2>/dev/null
else
    echo "(vision_tool not compiled — see SKILL.md Step 1)"
fi
echo ""

# Section 4: ImageMagick Analysis
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🔍 SECTION 4: IMAGEMAGICK ANALYSIS"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if command -v magick &>/dev/null; then
    magick identify -verbose "$ABS_PATH" 2>/dev/null | head -60
else
    echo "(ImageMagick not installed)"
fi
echo ""

# Section 5: AI Vision Model Description
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🤖 SECTION 5: AI DESCRIPTION (Vision Language Model)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

MODEL="moondream"
[ -f "$SCRIPT_DIR/../.vlm_model" ] && MODEL=$(cat "$SCRIPT_DIR/../.vlm_model" | tr -d '[:space:]')

if command -v ollama &>/dev/null && ollama list 2>/dev/null | grep -q "$MODEL"; then
    bash "$SCRIPT_DIR/vlm_query.sh" "$ABS_PATH" "Describe this image comprehensively. Include: subjects, setting, colors, mood, composition, and any notable details."
else
    echo "($MODEL not available — run: ollama pull $MODEL)"
fi
echo ""

echo "╔══════════════════════════════════════════════════════════╗"
echo "║                    AUDIT COMPLETE                       ║"
echo "╚══════════════════════════════════════════════════════════╝"
