# 🖼️ Image Explorer — Antigravity Agent Skill

An advanced, locally-powered image exploration and manipulation agent skill for
[Google Antigravity](https://github.com/google/antigravity). Optimized for
**macOS Apple Silicon** with 8GB RAM.

All processing happens **on-device** — no cloud APIs, no data leaves your machine.

---

## ✨ What It Does

| Tier | Tool | Capabilities |
|------|------|-------------|
| 🍎 **Apple Vision** (Neural Engine) | `vision_tool` | OCR, face detection, body pose, barcodes/QR, saliency, classification, animal detection, rectangle detection |
| 🤖 **Moondream VLM** (1.7GB) | Ollama | Image captioning, visual Q&A, scene understanding, object counting |
| 🔧 **ImageMagick 7** | `magick` | Resize, crop, convert, effects, compare, montage, annotate, watermark |
| 📋 **Utilities** | `exiftool` `sips` `tesseract` `ffmpeg` | Metadata, fast native ops, OCR, video frame extraction |

**20+ capabilities** across 4 tiers, all running locally on your Mac.

---

## 🚀 Quick Install

```bash
# One-line install
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/image-explorer-skill/main/install.sh | bash
```

Or manually:

```bash
# 1. Clone to Antigravity global skills
git clone https://github.com/YOUR_USERNAME/image-explorer-skill.git \
  ~/.gemini/config/skills/image-explorer

# 2. Run the install script
bash ~/.gemini/config/skills/image-explorer/install.sh
```

### What the installer does:
- Installs Homebrew dependencies (`imagemagick`, `exiftool`, `tesseract`, `ffmpeg`)
- Compiles the `vision_tool` Swift CLI (Apple Vision framework wrapper)
- Pulls the `moondream` model via Ollama (1.7GB)
- Validates everything works

---

## 📋 Requirements

- **macOS** on Apple Silicon (M1/M2/M3/M4) — Intel Macs work but without Neural Engine acceleration
- **8GB+ RAM** — designed for the 8GB sweet spot
- **Homebrew** — for dependency management
- **Ollama** — for the Moondream vision model ([install](https://ollama.com))
- **Xcode Command Line Tools** — for Swift compilation (`xcode-select --install`)

---

## 🛠️ Usage

Once installed, the skill is **automatically activated** by Antigravity when you ask
about images. Just talk naturally:

> "Analyze this image for me"
> "What text is in this screenshot?"
> "Optimize these photos for my website"
> "Compare these two images"
> "Are there any faces in this photo?"

### Direct CLI Usage

```bash
# Apple Vision
vision_tool ocr photo.png           # Read text
vision_tool faces group.jpg          # Detect faces
vision_tool classify landscape.jpg   # Classify content
vision_tool audit image.jpg          # Run ALL detections

# Moondream (AI description)
bash ~/.gemini/config/skills/image-explorer/scripts/moondream_query.sh \
  photo.jpg "Describe this image in detail"

# Full audit (all tools combined)
bash ~/.gemini/config/skills/image-explorer/scripts/image_audit.sh photo.jpg

# Batch optimize for web
bash ~/.gemini/config/skills/image-explorer/scripts/batch_optimize.sh \
  ./photos ./output 1920 82
```

---

## 🧠 Memory Budget (8GB M2)

| Component | RAM Usage |
|-----------|-----------|
| macOS + System | ~3.0 GB |
| Moondream (loaded) | ~1.8 GB |
| ImageMagick (peak) | ~0.25 GB |
| Vision (Neural Engine) | ~0.05 GB |
| **Headroom** | **~2.9 GB** |

> Apple Vision runs on the dedicated **Neural Engine** — it doesn't compete for RAM.
> Moondream at 1B params (Q4_0) is the optimal model for 8GB.

---

## 📁 Skill Structure

```
image-explorer-skill/
├── SKILL.md                    # Agent skill instructions
├── install.sh                  # One-step installer
├── scripts/
│   ├── vision_tool.swift       # Apple Vision CLI (compiled to ~/.local/bin/)
│   ├── moondream_query.sh      # Ollama Moondream helper
│   ├── image_audit.sh          # Full 5-section audit pipeline
│   └── batch_optimize.sh       # Batch web optimization
├── references/
│   ├── apple_vision_ref.md     # Vision framework reference
│   └── imagemagick_ref.md      # ImageMagick 7 cheatsheet
├── examples/                   # Example outputs
└── resources/                  # Additional assets
```

---

## 🤝 Using in Your Own Projects

### Global (all projects — default install location)
```
~/.gemini/config/skills/image-explorer/
```

### Per-project (check into your repo)
```bash
cp -R ~/.gemini/config/skills/image-explorer .agents/skills/image-explorer
```

### Via `skills.json` (custom path)
```json
{
  "skills": [
    { "path": "/path/to/image-explorer-skill" }
  ]
}
```

---

## 📄 License

MIT License — see [LICENSE](./LICENSE).

---

## 🙏 Credits

- [Apple Vision Framework](https://developer.apple.com/documentation/vision)
- [Ollama](https://ollama.com) + [Moondream](https://moondream.ai)
- [ImageMagick](https://imagemagick.org)
- [ExifTool](https://exiftool.org)
- Built for [Google Antigravity](https://github.com/google/antigravity)
