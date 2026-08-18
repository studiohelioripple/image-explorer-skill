#!/usr/bin/env swift
// vision_tool.swift — Apple Vision Framework CLI for macOS
// Compile: swiftc -O -o ~/.local/bin/vision_tool vision_tool.swift -framework Vision -framework AppKit

import Foundation
import AppKit
import Vision

// MARK: - Helpers

func loadImage(path: String) -> CGImage? {
    guard let url = URL(string: "file://\(path)") ?? URL(fileURLWithPath: path) as URL?,
          let source = CGImageSourceCreateWithURL(url as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        let absPath = (path as NSString).expandingTildeInPath
        let absURL = URL(fileURLWithPath: absPath)
        guard let source = CGImageSourceCreateWithURL(absURL as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
            fputs("Error: Cannot load image at '\(path)'\n", stderr)
            return nil
        }
        return image
    }
    return image
}

func runRequest(_ request: VNRequest, on image: CGImage) -> [Any]? {
    let handler = VNImageRequestHandler(cgImage: image, options: [:])
    do {
        try handler.perform([request])
        return request.results
    } catch {
        fputs("Error: \(error.localizedDescription)\n", stderr)
        return nil
    }
}

func formatRect(_ box: CGRect) -> String {
    return String(format: "x:%.3f y:%.3f w:%.3f h:%.3f", box.origin.x, box.origin.y, box.size.width, box.size.height)
}

// MARK: - OCR

func performOCR(imagePath: String, fast: Bool) {
    guard let image = loadImage(path: imagePath) else { return }
    let request = VNRecognizeTextRequest()
    request.recognitionLevel = fast ? .fast : .accurate
    request.usesLanguageCorrection = true
    
    guard let results = runRequest(request, on: image) as? [VNRecognizedTextObservation] else {
        print("No text found.")
        return
    }
    
    if results.isEmpty {
        print("No text detected in the image.")
        return
    }
    
    print("--- OCR Results (\(results.count) regions) ---")
    for (i, observation) in results.enumerated() {
        if let candidate = observation.topCandidates(1).first {
            let conf = String(format: "%.2f", candidate.confidence)
            let box = formatRect(observation.boundingBox)
            print("[\(i+1)] confidence:\(conf) box:[\(box)]")
            print("    text: \"\(candidate.string)\"")
        }
    }
}

// MARK: - Face Detection

func detectFaces(imagePath: String) {
    guard let image = loadImage(path: imagePath) else { return }
    let request = VNDetectFaceLandmarksRequest()
    
    guard let results = runRequest(request, on: image) as? [VNFaceObservation] else {
        print("No faces found.")
        return
    }
    
    if results.isEmpty {
        print("No faces detected in the image.")
        return
    }
    
    print("--- Face Detection (\(results.count) face(s)) ---")
    for (i, face) in results.enumerated() {
        let conf = face.confidence
        let box = formatRect(face.boundingBox)
        print("Face \(i+1): confidence:\(String(format: "%.2f", conf)) box:[\(box)]")
        
        if let landmarks = face.landmarks {
            if let leftEye = landmarks.leftEye {
                print("  Left eye: \(leftEye.pointCount) points")
            }
            if let rightEye = landmarks.rightEye {
                print("  Right eye: \(rightEye.pointCount) points")
            }
            if let nose = landmarks.nose {
                print("  Nose: \(nose.pointCount) points")
            }
            if let outerLips = landmarks.outerLips {
                print("  Mouth: \(outerLips.pointCount) points")
            }
            if let faceContour = landmarks.faceContour {
                print("  Face contour: \(faceContour.pointCount) points")
            }
        }
        
        if let yaw = face.yaw {
            print("  Yaw: \(String(format: "%.2f", yaw.doubleValue)) rad")
        }
        if let roll = face.roll {
            print("  Roll: \(String(format: "%.2f", roll.doubleValue)) rad")
        }
    }
}

// MARK: - Body/Pose Detection

func detectBodies(imagePath: String) {
    guard let image = loadImage(path: imagePath) else { return }
    let request = VNDetectHumanBodyPoseRequest()
    
    guard let results = runRequest(request, on: image) as? [VNHumanBodyPoseObservation] else {
        print("No bodies found.")
        return
    }
    
    if results.isEmpty {
        print("No human body poses detected.")
        return
    }
    
    print("--- Body Pose Detection (\(results.count) body/bodies) ---")
    for (i, body) in results.enumerated() {
        print("Body \(i+1):")
        if let points = try? body.recognizedPoints(.all) {
            let sortedPoints = points.sorted(by: { "\($0.key)" < "\($1.key)" })
            for (key, point) in sortedPoints {
                if point.confidence > 0.1 {
                    print("  \(key): x:\(String(format: "%.3f", point.location.x)) y:\(String(format: "%.3f", point.location.y)) conf:\(String(format: "%.2f", point.confidence))")
                }
            }
        }
    }
}

// MARK: - Barcode Detection

func detectBarcodes(imagePath: String) {
    guard let image = loadImage(path: imagePath) else { return }
    let request = VNDetectBarcodesRequest()
    
    guard let results = runRequest(request, on: image) as? [VNBarcodeObservation] else {
        print("No barcodes found.")
        return
    }
    
    if results.isEmpty {
        print("No barcodes or QR codes detected.")
        return
    }
    
    print("--- Barcode Detection (\(results.count) code(s)) ---")
    for (i, barcode) in results.enumerated() {
        let box = formatRect(barcode.boundingBox)
        let symbology = barcode.symbology.rawValue
        let payload = barcode.payloadStringValue ?? "(binary data)"
        print("[\(i+1)] type:\(symbology) box:[\(box)]")
        print("    payload: \"\(payload)\"")
    }
}

// MARK: - Saliency

func detectSaliency(imagePath: String) {
    guard let image = loadImage(path: imagePath) else { return }
    
    // Attention-based saliency
    let attentionReq = VNGenerateAttentionBasedSaliencyImageRequest()
    if let results = runRequest(attentionReq, on: image) as? [VNSaliencyImageObservation],
       let saliency = results.first {
        print("--- Attention Saliency ---")
        if let salientObjects = saliency.salientObjects {
            for (i, obj) in salientObjects.enumerated() {
                let box = formatRect(obj.boundingBox)
                print("  Region \(i+1): box:[\(box)] confidence:\(String(format: "%.2f", obj.confidence))")
            }
        } else {
            print("  No distinct salient objects found")
        }
    }
    
    // Objectness-based saliency
    let objectnessReq = VNGenerateObjectnessBasedSaliencyImageRequest()
    if let results = runRequest(objectnessReq, on: image) as? [VNSaliencyImageObservation],
       let saliency = results.first {
        print("--- Objectness Saliency ---")
        if let salientObjects = saliency.salientObjects {
            for (i, obj) in salientObjects.enumerated() {
                let box = formatRect(obj.boundingBox)
                print("  Region \(i+1): box:[\(box)] confidence:\(String(format: "%.2f", obj.confidence))")
            }
        } else {
            print("  No distinct objects found")
        }
    }
}

// MARK: - Classification

func classifyImage(imagePath: String) {
    guard let image = loadImage(path: imagePath) else { return }
    let request = VNClassifyImageRequest()
    
    guard let results = runRequest(request, on: image) as? [VNClassificationObservation] else {
        print("Classification failed.")
        return
    }
    
    let topResults = results
        .filter { $0.confidence > 0.01 }
        .sorted { $0.confidence > $1.confidence }
        .prefix(10)
    
    if topResults.isEmpty {
        print("No confident classifications.")
        return
    }
    
    print("--- Image Classification (top \(topResults.count)) ---")
    for (i, result) in topResults.enumerated() {
        let pct = String(format: "%.1f%%", result.confidence * 100)
        print("  \(i+1). \(result.identifier) — \(pct)")
    }
}

// MARK: - Animal Detection

func detectAnimals(imagePath: String) {
    guard let image = loadImage(path: imagePath) else { return }
    let request = VNRecognizeAnimalsRequest()
    
    guard let results = runRequest(request, on: image) as? [VNRecognizedObjectObservation] else {
        print("No animals found.")
        return
    }
    
    if results.isEmpty {
        print("No animals detected in the image.")
        return
    }
    
    print("--- Animal Detection (\(results.count) animal(s)) ---")
    for (i, animal) in results.enumerated() {
        let box = formatRect(animal.boundingBox)
        let labels = animal.labels.map { "\($0.identifier)(\(String(format: "%.1f%%", $0.confidence * 100)))" }.joined(separator: ", ")
        print("  \(i+1). [\(box)] \(labels)")
    }
}

// MARK: - Rectangle Detection

func detectRectangles(imagePath: String) {
    guard let image = loadImage(path: imagePath) else { return }
    let request = VNDetectRectanglesRequest()
    request.maximumObservations = 10
    request.minimumConfidence = 0.5
    
    guard let results = runRequest(request, on: image) as? [VNRectangleObservation] else {
        print("No rectangles found.")
        return
    }
    
    if results.isEmpty {
        print("No rectangles detected.")
        return
    }
    
    print("--- Rectangle Detection (\(results.count) rectangle(s)) ---")
    for (i, rect) in results.enumerated() {
        print("  \(i+1). confidence:\(String(format: "%.2f", rect.confidence))")
        print("     topLeft: (\(String(format: "%.3f", rect.topLeft.x)), \(String(format: "%.3f", rect.topLeft.y)))")
        print("     topRight: (\(String(format: "%.3f", rect.topRight.x)), \(String(format: "%.3f", rect.topRight.y)))")
        print("     bottomLeft: (\(String(format: "%.3f", rect.bottomLeft.x)), \(String(format: "%.3f", rect.bottomLeft.y)))")
        print("     bottomRight: (\(String(format: "%.3f", rect.bottomRight.x)), \(String(format: "%.3f", rect.bottomRight.y)))")
    }
}

// MARK: - Full Audit

func fullAudit(imagePath: String) {
    print("========================================")
    print("FULL IMAGE AUDIT: \(imagePath)")
    print("========================================\n")
    
    performOCR(imagePath: imagePath, fast: false)
    print("")
    detectFaces(imagePath: imagePath)
    print("")
    detectBarcodes(imagePath: imagePath)
    print("")
    classifyImage(imagePath: imagePath)
    print("")
    detectAnimals(imagePath: imagePath)
    print("")
    detectSaliency(imagePath: imagePath)
    print("")
    detectRectangles(imagePath: imagePath)
    
    print("\n========================================")
    print("AUDIT COMPLETE")
    print("========================================")
}

// MARK: - Main

let args = CommandLine.arguments
if args.count < 2 {
    let usage = """
    Usage: vision_tool <command> [options] <image_path>
    
    Commands:
      ocr [--fast]    Recognize text (accurate or fast mode)
      faces           Detect faces with landmarks
      bodies          Detect human body poses
      barcodes        Detect barcodes and QR codes
      saliency        Find visually important regions
      classify        Classify image content
      animals         Detect and identify animals
      rectangles      Detect rectangles/documents
      audit           Run ALL detections at once
    
    Examples:
      vision_tool ocr photo.jpg
      vision_tool ocr --fast screenshot.png
      vision_tool faces group_photo.jpg
      vision_tool classify landscape.png
      vision_tool audit document.pdf
    """
    print(usage)
    exit(0)
}

let command = args[1].lowercased()

switch command {
case "ocr":
    let fast = args.contains("--fast")
    let imagePath = args.last!
    performOCR(imagePath: imagePath, fast: fast)

case "faces":
    guard args.count >= 3 else { fputs("Error: Missing image path\n", stderr); exit(1) }
    detectFaces(imagePath: args[2])

case "bodies":
    guard args.count >= 3 else { fputs("Error: Missing image path\n", stderr); exit(1) }
    detectBodies(imagePath: args[2])

case "barcodes":
    guard args.count >= 3 else { fputs("Error: Missing image path\n", stderr); exit(1) }
    detectBarcodes(imagePath: args[2])

case "saliency":
    guard args.count >= 3 else { fputs("Error: Missing image path\n", stderr); exit(1) }
    detectSaliency(imagePath: args[2])

case "classify":
    guard args.count >= 3 else { fputs("Error: Missing image path\n", stderr); exit(1) }
    classifyImage(imagePath: args[2])

case "animals":
    guard args.count >= 3 else { fputs("Error: Missing image path\n", stderr); exit(1) }
    detectAnimals(imagePath: args[2])

case "rectangles":
    guard args.count >= 3 else { fputs("Error: Missing image path\n", stderr); exit(1) }
    detectRectangles(imagePath: args[2])

case "audit":
    guard args.count >= 3 else { fputs("Error: Missing image path\n", stderr); exit(1) }
    fullAudit(imagePath: args[2])

default:
    fputs("Error: Unknown command '\(command)'. Run without arguments for help.\n", stderr)
    exit(1)
}
