#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation

let outputDir = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "App/Assets.xcassets/AppIcon.appiconset"

let fm = FileManager.default
try fm.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

func cgColor(_ hex: UInt32, alpha: CGFloat = 1.0) -> CGColor {
    let r = CGFloat((hex >> 16) & 0xFF) / 255.0
    let g = CGFloat((hex >> 8) & 0xFF) / 255.0
    let b = CGFloat(hex & 0xFF) / 255.0
    return CGColor(colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!, components: [r, g, b, alpha])!
}

func renderIcon(pixelSize: Int) -> Data {
    let size = CGFloat(pixelSize)
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    let ctx = CGContext(
        data: nil,
        width: pixelSize,
        height: pixelSize,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!

    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    let inset = size * 0.085
    let cardRect = CGRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
    let cornerRadius = cardRect.width * 0.225

    // Minimalist #0b0b0d squircle
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)
    ctx.setFillColor(cgColor(0x0B0B0D))
    ctx.addPath(cardPath)
    ctx.fillPath()

    ctx.addPath(cardPath)
    ctx.setStrokeColor(cgColor(0x26262B))
    ctx.setLineWidth(max(1.0, size * 0.012))
    ctx.strokePath()

    // Inner TUI box border (--line2 #3a3a41)
    let innerInset = cardRect.width * 0.11
    let innerRect = cardRect.insetBy(dx: innerInset, dy: innerInset)
    let innerRadius = innerRect.width * 0.12
    let innerPath = CGPath(roundedRect: innerRect, cornerWidth: innerRadius, cornerHeight: innerRadius, transform: nil)
    ctx.addPath(innerPath)
    ctx.setStrokeColor(cgColor(0x3A3A41))
    ctx.setLineWidth(max(1.0, size * 0.010))
    ctx.strokePath()

    // Centered crisp monospace "09:41" with lime colon accent (#a3e635)
    let nsCtx = NSGraphicsContext(cgContext: ctx, flipped: false)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = nsCtx

    let fontSize = size * 0.175
    let font = NSFont.monospacedSystemFont(ofSize: fontSize, weight: .semibold)
    let text = NSMutableAttributedString(
        string: "09:41",
        attributes: [
            .font: font,
            .foregroundColor: NSColor(cgColor: cgColor(0xE6E6E9))!
        ]
    )
    text.addAttribute(.foregroundColor, value: NSColor(cgColor: cgColor(0xA3E635))!, range: NSRange(location: 2, length: 1))

    let textSize = text.size()
    let textOrigin = CGPoint(
        x: innerRect.midX - textSize.width / 2,
        y: innerRect.midY - textSize.height * 0.48
    )
    text.draw(at: textOrigin)
    NSGraphicsContext.restoreGraphicsState()

    let cgImage = ctx.makeImage()!
    let rep = NSBitmapImageRep(cgImage: cgImage)
    return rep.representation(using: .png, properties: [:])!
}

let specs: [(size: Int, scale: Int, filename: String)] = [
    (16, 1, "icon_16x16.png"),
    (16, 2, "icon_16x16@2x.png"),
    (32, 1, "icon_32x32.png"),
    (32, 2, "icon_32x32@2x.png"),
    (128, 1, "icon_128x128.png"),
    (128, 2, "icon_128x128@2x.png"),
    (256, 1, "icon_256x256.png"),
    (256, 2, "icon_256x256@2x.png"),
    (512, 1, "icon_512x512.png"),
    (512, 2, "icon_512x512@2x.png")
]

for spec in specs {
    let data = renderIcon(pixelSize: spec.size * spec.scale)
    try data.write(to: URL(fileURLWithPath: "\(outputDir)/\(spec.filename)"))
}

let imagesJSON = specs.map { spec -> [String: String] in
    [
        "filename": spec.filename,
        "idiom": "mac",
        "scale": "\(spec.scale)x",
        "size": "\(spec.size)x\(spec.size)"
    ]
}

let contents: [String: Any] = [
    "images": imagesJSON,
    "info": ["author": "xcode", "version": 1]
]

let jsonData = try JSONSerialization.data(withJSONObject: contents, options: [.prettyPrinted, .sortedKeys])
try jsonData.write(to: URL(fileURLWithPath: "\(outputDir)/Contents.json"))

let assetRoot = (outputDir as NSString).deletingLastPathComponent
let rootContents = try JSONSerialization.data(withJSONObject: ["info": ["author": "xcode", "version": 1]], options: [.prettyPrinted, .sortedKeys])
try rootContents.write(to: URL(fileURLWithPath: "\(assetRoot)/Contents.json"))

print("Generated \(specs.count) icon sizes in \(outputDir)")
