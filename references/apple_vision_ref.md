# Apple Vision Framework Reference

Quick reference for all Apple Vision capabilities used by the `vision_tool` CLI.

## Supported Vision Requests

| Request | What It Does | Performance |
|---------|-------------|-------------|
| `VNRecognizeTextRequest` | OCR — extracts text from images | ~200ms accurate, ~50ms fast |
| `VNDetectFaceLandmarksRequest` | Face detection with facial landmarks | ~100ms |
| `VNDetectHumanBodyPoseRequest` | Body skeleton keypoint detection | ~150ms |
| `VNDetectBarcodesRequest` | Barcode/QR code detection & decoding | ~50ms |
| `VNGenerateAttentionBasedSaliencyImageRequest` | Where humans look first | ~80ms |
| `VNGenerateObjectnessBasedSaliencyImageRequest` | Where objects are | ~80ms |
| `VNClassifyImageRequest` | 1000+ scene/object categories | ~100ms |
| `VNRecognizeAnimalsRequest` | Cat/Dog detection | ~80ms |
| `VNDetectRectanglesRequest` | Document/card edge detection | ~50ms |

## Coordinate System

- Apple Vision uses a **normalized coordinate system** (0.0 to 1.0)
- Origin is at the **bottom-left** (not top-left like most image formats)
- To convert to pixel coordinates:
  - `pixel_x = normalized_x * image_width`
  - `pixel_y = (1.0 - normalized_y) * image_height`  (flip Y axis)

## OCR Language Support

The `VNRecognizeTextRequest` supports:
- English, French, German, Italian, Portuguese, Spanish, Chinese (Simplified/Traditional),
  Japanese, Korean, and many more
- Both printed and handwritten text
- `accurate` mode uses neural network with language correction
- `fast` mode uses simpler pattern matching

## Classification Categories

`VNClassifyImageRequest` can recognize 1000+ categories including:
- Scenes: beach, mountain, city, forest, indoor, outdoor
- Objects: car, dog, cat, flower, food, building
- Activities: running, swimming, cooking
- Textures: wood, metal, fabric, stone

## Neural Engine Acceleration

On Apple Silicon (M1/M2/M3):
- All Vision requests run on the **Neural Engine** (ANE)
- Near-zero CPU overhead, minimal RAM usage
- 10-50x faster than CPU-only processing
- Allows concurrent operations without memory pressure

## Limitations

- Maximum image size: ~16384×16384 pixels (scales down automatically)
- Video: Use frame extraction first (ffmpeg), then process frames
- No GPU memory allocation — uses shared unified memory
- Classification taxonomy is fixed (Apple's trained model)
