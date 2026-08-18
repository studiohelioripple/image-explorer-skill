#!/bin/bash
# install.sh — Image Explorer Skill installer for macOS Apple Silicon
# Usage: bash install.sh
# Or: curl -fsSL https://raw.githubusercontent.com/studiohelioripple/image-explorer-skill/main/install.sh | bash

set -euo pipefail

SKILL_DIR="${SKILL_DIR:-$(cd "$(dirname "$0")" && pwd)}"
VISION_BIN="$HOME/.local/bin/vision_tool"

echo "╔══════════════════════════════════════════════════════════╗"
echo "║       Image Explorer Skill — Installer                  ║"
echo "╚══════════════════════════════════════════════════════════╝"
echo ""

# ── Step 0: Detect environment ──────────────────────────────────
ARCH=$(uname -m)
echo "🖥  System: $(sw_vers -productName) $(sw_vers -productVersion) ($ARCH)"
MEM_GB=$(( $(sysctl -n hw.memsize) / 1073741824 ))
echo "💾 RAM: ${MEM_GB}GB"
echo ""

if [ "$ARCH" != "arm64" ]; then
    echo "⚠️  Warning: Not Apple Silicon. Neural Engine acceleration unavailable."
    echo "   The skill will still work, but Apple Vision will run on CPU."
    echo ""
fi

# ── Step 1: Check prerequisites ─────────────────────────────────
echo "━━━ Step 1/5: Checking prerequisites ━━━"

# Homebrew
if ! command -v brew &>/dev/null; then
    echo "❌ Homebrew not found. Install from https://brew.sh"
    exit 1
fi
echo "  ✅ Homebrew"

# Xcode CLI tools
if ! xcode-select -p &>/dev/null; then
    echo "  📦 Installing Xcode Command Line Tools..."
    xcode-select --install
    echo "  ⏳ Please complete the Xcode installation and re-run this script."
    exit 1
fi
echo "  ✅ Xcode Command Line Tools"

# Ollama
if ! command -v ollama &>/dev/null; then
    echo "  ❌ Ollama not found. Install from https://ollama.com"
    echo "     Then re-run this script."
    exit 1
fi
echo "  ✅ Ollama"
echo ""

# ── Step 2: Install Homebrew dependencies ───────────────────────
echo "━━━ Step 2/5: Installing dependencies ━━━"

DEPS=(imagemagick exiftool tesseract ffmpeg)
for dep in "${DEPS[@]}"; do
    if brew list "$dep" &>/dev/null; then
        echo "  ✅ $dep (already installed)"
    else
        echo "  📦 Installing $dep..."
        brew install "$dep" 2>&1 | tail -1
    fi
done
echo ""

# ── Step 3: Compile Apple Vision CLI ────────────────────────────
echo "━━━ Step 3/5: Compiling vision_tool ━━━"

SWIFT_SRC="$SKILL_DIR/scripts/vision_tool.swift"
if [ ! -f "$SWIFT_SRC" ]; then
    # Fallback if running via curl
    SWIFT_SRC="/tmp/vision_tool.swift"
    curl -sSL "https://raw.githubusercontent.com/studiohelioripple/image-explorer-skill/main/scripts/vision_tool.swift" -o "$SWIFT_SRC"
fi

mkdir -p "$(dirname "$VISION_BIN")"
echo "  🔨 Compiling vision_tool.swift → $VISION_BIN"
swiftc -O -o "$VISION_BIN" "$SWIFT_SRC" -framework Vision -framework AppKit 2>&1
chmod +x "$VISION_BIN"

# Verify PATH
if ! echo "$PATH" | tr ':' '\n' | grep -q "$HOME/.local/bin"; then
    echo "  ⚠️  ~/.local/bin is not in PATH. Add to your shell profile:"
    echo "     export PATH=\"\$HOME/.local/bin:\$PATH\""
fi
echo "  ✅ vision_tool compiled"
echo ""

# ── Step 4: Choose and Pull VLM Model ───────────────────────────
echo "━━━ Step 4/5: Setting up AI Vision Model ━━━"

if [ "$MEM_GB" -ge 16 ]; then
    REC_MODEL="llava-llama3"
    ALT_MODEL="moondream"
    echo "  ℹ️  Detected ${MEM_GB}GB RAM. A larger, more powerful model is recommended."
else
    REC_MODEL="moondream"
    ALT_MODEL="llava-llama3"
    echo "  ℹ️  Detected ${MEM_GB}GB RAM. A lightweight model is recommended."
fi

echo "  1) $REC_MODEL (Recommended for your hardware)"
echo "  2) $ALT_MODEL"

# Determine if interactive
CHOICE=1
if [ -t 0 ]; then
    read -p "  Select model to install [1]: " CHOICE
else
    read -p "  Select model to install [1]: " CHOICE < /dev/tty || CHOICE=1
fi

if [ "$CHOICE" == "2" ]; then
    SELECTED_MODEL="$ALT_MODEL"
else
    SELECTED_MODEL="$REC_MODEL"
fi

echo "  ✅ Selected model: $SELECTED_MODEL"
echo "$SELECTED_MODEL" > "$SKILL_DIR/.vlm_model"

MODELS=$(ollama list 2>/dev/null || true)
if echo "$MODELS" | grep -q "$SELECTED_MODEL"; then
    echo "  ✅ $SELECTED_MODEL (already pulled)"
else
    echo "  📦 Pulling $SELECTED_MODEL... this may take a few minutes."
    ollama pull "$SELECTED_MODEL"
fi
echo ""

# ── Step 5: Install skill to global config ──────────────────────
echo "━━━ Step 5/5: Installing skill ━━━"

GLOBAL_SKILL_DIR="$HOME/.gemini/config/skills/image-explorer"

# If we downloaded via curl, we need to clone the repo into the global dir
if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
    echo "  📂 Cloning repository to $GLOBAL_SKILL_DIR..."
    rm -rf "$GLOBAL_SKILL_DIR"
    git clone -q https://github.com/studiohelioripple/image-explorer-skill.git "$GLOBAL_SKILL_DIR"
    echo "$SELECTED_MODEL" > "$GLOBAL_SKILL_DIR/.vlm_model"
else
    if [ "$SKILL_DIR" != "$GLOBAL_SKILL_DIR" ]; then
        echo "  📂 Copying to $GLOBAL_SKILL_DIR"
        mkdir -p "$GLOBAL_SKILL_DIR"
        cp -R "$SKILL_DIR/SKILL.md" "$GLOBAL_SKILL_DIR/"
        cp -R "$SKILL_DIR/scripts" "$GLOBAL_SKILL_DIR/"
        cp -R "$SKILL_DIR/references" "$GLOBAL_SKILL_DIR/"
        cp "$SKILL_DIR/.vlm_model" "$GLOBAL_SKILL_DIR/.vlm_model" 2>/dev/null || true
        [ -d "$SKILL_DIR/examples" ] && cp -R "$SKILL_DIR/examples" "$GLOBAL_SKILL_DIR/"
        [ -d "$SKILL_DIR/resources" ] && cp -R "$SKILL_DIR/resources" "$GLOBAL_SKILL_DIR/"
    fi
fi

chmod +x "$GLOBAL_SKILL_DIR/scripts/"*.sh 2>/dev/null || true
echo "  ✅ Skill installed globally"
echo ""

# ── Verification ────────────────────────────────────────────────
echo "━━━ Verification ━━━"
PASS=0
FAIL=0

check() {
    if $1 &>/dev/null; then
        echo "  ✅ $2"
        PASS=$((PASS + 1))
    else
        echo "  ❌ $2"
        FAIL=$((FAIL + 1))
    fi
}

check "command -v magick" "ImageMagick"
check "command -v exiftool" "exiftool"
check "command -v tesseract" "tesseract"
check "command -v ffmpeg" "ffmpeg"
check "test -x $VISION_BIN" "vision_tool"
check "ollama list 2>/dev/null | grep -q $SELECTED_MODEL" "$SELECTED_MODEL model"
check "test -f $GLOBAL_SKILL_DIR/SKILL.md" "Skill installed globally"

echo ""
echo "╔══════════════════════════════════════════════════════════╗"
if [ $FAIL -eq 0 ]; then
    echo "║  ✅ Installation complete! ($PASS/$PASS checks passed)     ║"
else
    echo "║  ⚠️  Partial install ($PASS/$((PASS+FAIL)) passed, $FAIL failed)         ║"
fi
echo "╠══════════════════════════════════════════════════════════╣"
echo "║  The skill is now available in all Antigravity sessions ║"
echo "║  Just ask: \"analyze this image\" or \"describe photo.jpg\" ║"
echo "╚══════════════════════════════════════════════════════════╝"
