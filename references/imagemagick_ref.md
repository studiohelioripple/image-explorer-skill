# ImageMagick 7 Quick Reference

## Key Differences from ImageMagick 6
- Use `magick` command (NOT `convert`, `identify`, `compare` directly)
- `magick identify` replaces `identify`
- `magick compare` replaces `compare`
- `magick montage` replaces `montage`

## Common Operations Cheatsheet

### Information
```bash
magick identify image.jpg              # Basic info
magick identify -verbose image.jpg     # Detailed info
magick image.jpg -format "%wx%h" info: # Just dimensions
magick image.jpg -format "%[colorspace]" info: # Color space
```

### Resize
```bash
magick in.jpg -resize 800x600   out.jpg  # Fit within (aspect preserved)
magick in.jpg -resize 800x600!  out.jpg  # Exact (may distort)
magick in.jpg -resize 800x600^  out.jpg  # Fill (crop overflow)
magick in.jpg -resize 50%       out.jpg  # Percentage
magick in.jpg -resize "1920x>"  out.jpg  # Downscale only if wider
```

### Color Adjustments
```bash
magick in.jpg -colorspace Gray out.jpg              # Grayscale
magick in.jpg -modulate 110,130,100 out.jpg         # Brightness/Saturation/Hue
magick in.jpg -brightness-contrast 10x20 out.jpg    # Direct B/C
magick in.jpg -auto-level out.jpg                   # Auto levels
magick in.jpg -auto-gamma out.jpg                   # Auto gamma
magick in.jpg -normalize out.jpg                    # Stretch histogram
magick in.jpg -equalize out.jpg                     # Histogram equalization
magick in.jpg -sepia-tone 80% out.jpg               # Sepia
magick in.jpg -negate out.jpg                       # Invert
```

### Effects
```bash
magick in.jpg -blur 0x8 out.jpg         # Gaussian blur
magick in.jpg -sharpen 0x2 out.jpg      # Sharpen
magick in.jpg -edge 1 out.jpg           # Edge detection
magick in.jpg -emboss 1 out.jpg         # Emboss
magick in.jpg -charcoal 2 out.jpg       # Charcoal sketch
magick in.jpg -sketch 0x20+120 out.jpg  # Pencil sketch
magick in.jpg -oil-paint 4 out.jpg      # Oil painting
magick in.jpg -vignette 0x20 out.jpg    # Vignette
```

### Crop & Transform
```bash
magick in.jpg -crop 400x300+100+50 out.jpg  # Crop WxH+X+Y
magick in.jpg -trim +repage out.jpg         # Auto-trim borders
magick in.jpg -rotate 90 out.jpg            # Rotate
magick in.jpg -flip out.jpg                 # Vertical flip
magick in.jpg -flop out.jpg                 # Horizontal flip
magick in.jpg -transpose out.jpg            # Diagonal flip
```

### Text & Annotation
```bash
magick in.jpg -gravity South -fill white -pointsize 36 \
  -annotate +0+20 "Hello World" out.jpg

magick in.jpg -gravity NorthWest -fill 'rgba(0,0,0,0.5)' \
  -draw "rectangle 0,0,300,50" -fill white -pointsize 20 \
  -annotate +10+35 "Watermark" out.jpg
```

### Format Conversion
```bash
magick in.png out.jpg      # PNG → JPEG
magick in.jpg out.webp     # JPEG → WebP
magick in.heic out.jpg     # HEIC → JPEG (if delegate available)
magick in.jpg out.avif     # JPEG → AVIF
magick in.svg out.png      # SVG → PNG
magick in.pdf[0] out.png   # PDF first page → PNG
```

### Comparison
```bash
magick compare a.jpg b.jpg diff.jpg                    # Visual diff
magick compare -metric RMSE a.jpg b.jpg null: 2>&1     # Root Mean Square Error
magick compare -metric SSIM a.jpg b.jpg null: 2>&1     # Structural Similarity
magick compare -metric AE a.jpg b.jpg null: 2>&1       # Absolute Error (pixel count)
magick compare -metric PSNR a.jpg b.jpg null: 2>&1     # Peak Signal-to-Noise Ratio
```

### Montage
```bash
magick montage *.jpg -geometry 200x200+5+5 -tile 4x3 sheet.jpg
magick montage a.jpg b.jpg c.jpg -tile x1 -geometry +2+2 strip.jpg
```

### Batch Processing
```bash
magick mogrify -resize 800x -quality 82 -path output/ *.jpg
```

## Web Optimization Best Practices
```bash
# Optimal JPEG for web
magick in.jpg -strip -quality 82 -resize "1920x1920>" \
  -sampling-factor 4:2:0 -interlace Plane out.jpg

# Progressive JPEG (better perceived loading)
magick in.jpg -strip -quality 82 -interlace Plane out.jpg
```

## Memory Note (8GB M2)
- ImageMagick uses disk-backed pixel cache for large images
- Default memory limit: ~256MB, disk limit: ~1GB
- Override: `magick -limit memory 512MB -limit disk 2GB ...`
- For very large panoramas, process in tiles
