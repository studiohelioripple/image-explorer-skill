#!/bin/bash
# batch_optimize.sh — Batch optimize images for web
# Usage: batch_optimize.sh <input_dir> <output_dir> [max_width] [quality]

set -euo pipefail

INPUT_DIR="${1:?Usage: batch_optimize.sh <input_dir> <output_dir> [max_width] [quality]}"
OUTPUT_DIR="${2:?Usage: batch_optimize.sh <input_dir> <output_dir> [max_width] [quality]}"
MAX_WIDTH="${3:-1920}"
QUALITY="${4:-82}"

mkdir -p "$OUTPUT_DIR"

echo "Optimizing images from: $INPUT_DIR"
echo "Output to: $OUTPUT_DIR"
echo "Max width: ${MAX_WIDTH}px | Quality: ${QUALITY}%"
echo ""

COUNT=0
for img in "$INPUT_DIR"/*.{jpg,jpeg,png,JPG,JPEG,PNG,heic,HEIC,webp,WEBP} 2>/dev/null; do
    [ -f "$img" ] || continue
    
    BASENAME=$(basename "$img")
    NAME="${BASENAME%.*}"
    
    echo "Processing: $BASENAME"
    
    # Generate optimized JPEG
    magick "$img" -resize "${MAX_WIDTH}x>" -strip -quality "$QUALITY" \
        -sampling-factor 4:2:0 -interlace Plane \
        "$OUTPUT_DIR/${NAME}.jpg" 2>/dev/null
    
    # Generate WebP variant
    magick "$img" -resize "${MAX_WIDTH}x>" -strip -quality "$QUALITY" \
        "$OUTPUT_DIR/${NAME}.webp" 2>/dev/null
    
    # Generate thumbnail
    magick "$img" -thumbnail 300x300 -strip -quality 75 \
        "$OUTPUT_DIR/${NAME}_thumb.jpg" 2>/dev/null
    
    ORIG_SIZE=$(stat -f%z "$img" 2>/dev/null || stat -c%s "$img" 2>/dev/null)
    NEW_SIZE=$(stat -f%z "$OUTPUT_DIR/${NAME}.jpg" 2>/dev/null || stat -c%s "$OUTPUT_DIR/${NAME}.jpg" 2>/dev/null)
    SAVINGS=$(( (ORIG_SIZE - NEW_SIZE) * 100 / ORIG_SIZE ))
    
    echo "  → ${NAME}.jpg (${SAVINGS}% smaller), .webp, _thumb.jpg"
    COUNT=$((COUNT + 1))
done

echo ""
echo "✅ Processed $COUNT images"
