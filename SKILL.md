---
name: image-explorer
description: >-
  Advanced image exploration, analysis, and manipulation skill optimized for
  macOS Apple Silicon (M2 8GB). Use when the user asks to analyze, describe,
  inspect, transform, convert, resize, crop, annotate, OCR, compare, or work
  with images. Combines Apple Vision framework (text recognition, face/body
  detection, barcode reading, saliency, classification), Ollama Moondream
  vision model (semantic understanding, captioning, visual Q&A), ImageMagick
  (transformations, compositing, format conversion), exiftool (metadata),
  macOS sips (fast native operations), tesseract (OCR), and ffmpeg (video
  frame extraction). Do NOT use for non-image tasks.
---

# Image Explorer Skill

A comprehensive, locally-powered image analysis and manipulation toolkit
designed for macOS Apple Silicon with 8GB RAM. All processing happens on-device
using native frameworks, CLI tools, and a small local vision model.

> **Memory-conscious**: All tool choices prioritize low RAM footprint.
> Moondream (~1.8GB VRAM) is the primary vision LLM. Apple Vision framework
> runs via the Neural Engine with near-zero CPU/RAM overhead.

---

## Tool Stack Overview

| Tool | Purpose | RAM Cost |
|------|---------|----------|
| **Apple Vision (Swift CLI)** | OCR, face detection, barcode, saliency, classification | ~50MB (Neural Engine) |
| **Ollama Moondream** | Image captioning, visual Q&A, semantic understanding | ~1.8GB |
| **ImageMagick 7** | Transform, convert, composite, annotate, resize | ~30MB |
| **exiftool** | EXIF/IPTC/XMP metadata read/write | ~5MB |
| **sips** (built-in) | Fast native resize, convert, rotate | ~10MB |
| **tesseract** | OCR (alternative to Vision) | ~30MB |
| **ffmpeg** | Extract frames from video | ~20MB |

---

## Quick Decision Tree

```
User wants to...
├── Understand/describe an image → Use Moondream (Step 5)
├── Read text from image → Use Apple Vision OCR (Step 1a) or tesseract
├── Detect faces/bodies → Use Apple Vision (Step 1b)
├── Read barcodes/QR codes → Use Apple Vision (Step 1c)
├── Find important regions → Use Apple Vision saliency (Step 1d)
├── Classify image content → Use Apple Vision classification (Step 1e)
├── Get image metadata (EXIF) → Use exiftool (Step 2)
├── Resize/crop/convert/rotate → Use sips (Step 3) or ImageMagick (Step 4)
├── Apply effects/filters → Use ImageMagick (Step 4)
├── Compare images → Use ImageMagick compare (Step 4f)
├── Create montage/collage → Use ImageMagick montage (Step 4g)
├── Extract video frames → Use ffmpeg (Step 6)
└── Ask questions about image → Use Moondream (Step 5b)
```

---

## Step 1: Apple Vision Framework (via Swift CLI)

The skill includes a compiled Swift CLI tool at
[`scripts/vision_tool.swift`](./scripts/vision_tool.swift).

### Compile (first use only)
```bash
swiftc -O -o ~/.local/bin/vision_tool \
  ~/.gemini/config/skills/image-explorer/scripts/vision_tool.swift \
  -framework Vision -framework AppKit
```

### 1a. OCR — Text Recognition
```bash
vision_tool ocr /path/to/image.png
# Returns all recognized text with confidence scores
# Supports: accurate (default) or fast mode
vision_tool ocr --fast /path/to/image.png
```

### 1b. Face & Body Detection
```bash
vision_tool faces /path/to/image.png
# Returns: bounding boxes, landmarks (eyes, nose, mouth), face count
vision_tool bodies /path/to/image.png
# Returns: body pose keypoints
```

### 1c. Barcode & QR Code Reading
```bash
vision_tool barcodes /path/to/image.png
# Returns: decoded payload, symbology type, bounding box
```

### 1d. Saliency Detection (Attention/Objectness)
```bash
vision_tool saliency /path/to/image.png
# Returns: attention-based and objectness-based heatmap regions
```

### 1e. Image Classification
```bash
vision_tool classify /path/to/image.png
# Returns: top-5 classification labels with confidence
```

### 1f. Animal Detection
```bash
vision_tool animals /path/to/image.png
# Returns: detected animal types and bounding boxes
```

---

## Step 2: Metadata Inspection (exiftool)

```bash
# Full metadata dump
exiftool /path/to/image.jpg

# Key fields only
exiftool -s -ImageSize -ColorSpace -FileType -CreateDate -GPSPosition /path/to/image.jpg

# Write/update metadata
exiftool -Title="My Photo" -Copyright="2026 Author" /path/to/image.jpg

# Strip all metadata (privacy)
exiftool -all= /path/to/image.jpg

# Compare metadata of two images
exiftool -s image1.jpg image2.jpg
```

---

## Step 3: Fast Native Operations (sips — built-in macOS)

```bash
# Get image properties
sips -g all /path/to/image.png

# Resize to fit within 800x600 (maintains aspect ratio)
sips --resampleHeightWidthMax 600 /path/to/image.png --out /path/to/resized.png

# Resize to exact width (height auto-calculated)
sips --resampleWidth 1024 /path/to/image.png --out /path/to/resized.png

# Convert format
sips -s format jpeg /path/to/image.png --out /path/to/image.jpg
sips -s format png /path/to/image.jpg --out /path/to/image.png
sips -s format heic /path/to/image.jpg --out /path/to/image.heic

# Rotate
sips --rotate 90 /path/to/image.png --out /path/to/rotated.png

# Flip
sips --flip horizontal /path/to/image.png --out /path/to/flipped.png

# Crop to 500x500 from center
sips --cropToHeightWidth 500 500 /path/to/image.png --out /path/to/cropped.png

# Set DPI
sips -s dpiHeight 300 -s dpiWidth 300 /path/to/image.png
```

---

## Step 4: Advanced Transformations (ImageMagick 7)

> **Important**: Use `magick` command (ImageMagick 7), NOT `convert`.

### 4a. Resize & Thumbnails
```bash
# Resize to 50% 
magick input.jpg -resize 50% output.jpg

# Resize to exact dimensions (may distort)
magick input.jpg -resize 800x600! output.jpg

# Thumbnail with quality
magick input.jpg -thumbnail 200x200 -quality 85 thumb.jpg
```

### 4b. Format Conversion
```bash
magick input.png output.webp
magick input.heic output.jpg
magick input.jpg -quality 90 output.avif
```

### 4c. Color & Effects
```bash
# Grayscale
magick input.jpg -colorspace Gray output.jpg

# Sepia tone
magick input.jpg -sepia-tone 80% output.jpg

# Blur
magick input.jpg -blur 0x8 output.jpg

# Sharpen
magick input.jpg -sharpen 0x2 output.jpg

# Adjust brightness/contrast
magick input.jpg -brightness-contrast 10x20 output.jpg

# Auto-enhance
magick input.jpg -auto-level -auto-gamma output.jpg

# Negate / invert colors
magick input.jpg -negate output.jpg
```

### 4d. Crop & Trim
```bash
# Crop 400x300 region starting at position 100,50
magick input.jpg -crop 400x300+100+50 output.jpg

# Auto-trim whitespace/borders
magick input.jpg -trim +repage output.jpg

# Add border/padding
magick input.jpg -bordercolor white -border 20x20 output.jpg
```

### 4e. Annotate & Watermark
```bash
# Add text
magick input.jpg -gravity South -fill white -pointsize 36 \
  -annotate +0+20 "Caption Text" output.jpg

# Add watermark overlay
magick input.jpg watermark.png -gravity Center \
  -compose dissolve -define compose:args=30 -composite output.jpg
```

### 4f. Compare Images
```bash
# Visual diff (outputs diff image + metric)
magick compare image1.jpg image2.jpg diff.jpg

# Get numerical similarity (SSIM-like)
magick compare -metric SSIM image1.jpg image2.jpg null: 2>&1
magick compare -metric RMSE image1.jpg image2.jpg null: 2>&1
```

### 4g. Montage / Collage
```bash
# Create contact sheet
magick montage *.jpg -geometry 200x200+5+5 -tile 4x3 montage.jpg

# Horizontal strip
magick montage img1.jpg img2.jpg img3.jpg -tile x1 -geometry +2+2 strip.jpg
```

### 4h. Image Information
```bash
# Detailed info
magick identify -verbose input.jpg | head -40

# Concise dimensions and format
magick identify input.jpg

# Histogram / color stats
magick input.jpg -format "%[fx:mean] %[fx:standard_deviation]" info:
```

---

## Step 5: Semantic Understanding (Ollama Moondream)

> **Prerequisite**: `ollama pull moondream` (only ~1.8GB, perfect for 8GB M2)
>
> If moondream is not available, the agent should inform the user and offer
> to retry `ollama pull moondream`, or fall back to Apple Vision classification.

### 5a. Image Captioning / Description
```bash
# Use the helper script for convenience:
bash ~/.gemini/config/skills/image-explorer/scripts/moondream_query.sh \
  /path/to/image.jpg "Describe this image in detail"

# Or use ollama directly via API:
IMAGE_BASE64=$(base64 -i /path/to/image.jpg)
curl -s http://localhost:11434/api/generate \
  -d "{
    \"model\": \"moondream\",
    \"prompt\": \"Describe this image in detail.\",
    \"images\": [\"$IMAGE_BASE64\"],
    \"stream\": false
  }" | python3 -c "import sys,json; print(json.load(sys.stdin)['response'])"
```

### 5b. Visual Question Answering
```bash
bash ~/.gemini/config/skills/image-explorer/scripts/moondream_query.sh \
  /path/to/image.jpg "What objects are on the table?"

bash ~/.gemini/config/skills/image-explorer/scripts/moondream_query.sh \
  /path/to/image.jpg "What is the dominant color in this image?"

bash ~/.gemini/config/skills/image-explorer/scripts/moondream_query.sh \
  /path/to/image.jpg "Is there any text visible in this image? If so, what does it say?"
```

### 5c. Batch Description
```bash
for img in /path/to/folder/*.jpg; do
  echo "=== $(basename "$img") ==="
  bash ~/.gemini/config/skills/image-explorer/scripts/moondream_query.sh \
    "$img" "Describe this image briefly in one sentence"
  echo ""
done
```

---

## Step 6: Video Frame Extraction (ffmpeg)

```bash
# Extract single frame at timestamp
ffmpeg -ss 00:01:30 -i video.mp4 -frames:v 1 frame.jpg

# Extract one frame per second
ffmpeg -i video.mp4 -vf "fps=1" frames/frame_%04d.jpg

# Extract keyframes only
ffmpeg -i video.mp4 -vf "select=eq(pict_type\,I)" -vsync vfr keyframe_%03d.jpg

# Create thumbnail grid from video
ffmpeg -i video.mp4 -vf "fps=1/10,scale=320:-1,tile=4x3" thumbnail_grid.jpg
```

---

## Step 7: Combined Workflows

### Full Image Audit
When the user asks to "analyze" or "explore" an image comprehensively:

1. Run `exiftool` for metadata
2. Run `magick identify -verbose` for technical details
3. Run `vision_tool ocr` for any text
4. Run `vision_tool faces` for face detection
5. Run `vision_tool classify` for classification
6. Run `vision_tool barcodes` for any codes
7. Run Moondream for semantic description
8. Present a unified report

### Image Optimization Pipeline
```bash
# Optimize JPEG for web
magick input.jpg -strip -quality 82 -resize "1920x1920>" -sampling-factor 4:2:0 \
  -interlace Plane optimized.jpg

# Create responsive set
for size in 320 640 1024 1920; do
  magick input.jpg -resize "${size}x>" -quality 82 "output_${size}w.jpg"
done
```

### Privacy Scrub
```bash
# Remove all metadata and faces
exiftool -all= image.jpg
vision_tool faces image.jpg  # Verify no faces if needed for anonymization
```

---

## Troubleshooting

- **vision_tool not compiled**: Run the compile command in Step 1
- **Moondream not available**: Run `ollama pull moondream` — if network fails,
  retry later. The skill still works for all non-semantic features.
- **Out of memory**: Close other apps. Moondream needs ~1.8GB. Don't run it
  alongside llama3.1 or mistral.
- **HEIC not supported by ImageMagick**: Use `sips` to convert HEIC→PNG first.
- **sips fails on some formats**: Fall back to ImageMagick.

---

## References

- [Apple Vision Framework Reference](./references/apple_vision_ref.md)
- [ImageMagick Cheatsheet](./references/imagemagick_ref.md)
