import AppKit
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import Foundation

guard CommandLine.arguments.count == 2 else {
    fputs("usage: generate-icon.swift <output.png>\n", stderr)
    exit(2)
}

let outputURL = URL(fileURLWithPath: CommandLine.arguments[1])
let size = 1024
let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let context = CGContext(
    data: nil,
    width: size,
    height: size,
    bitsPerComponent: 8,
    bytesPerRow: size * 4,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else {
    fputs("could not create bitmap context\n", stderr)
    exit(1)
}

func color(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(red: red, green: green, blue: blue, alpha: alpha)
}

func roundedPath(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat, radius: CGFloat) -> CGPath {
    CGPath(
        roundedRect: CGRect(x: x, y: y, width: width, height: height),
        cornerWidth: radius,
        cornerHeight: radius,
        transform: nil
    )
}

func fillRounded(_ path: CGPath, color: CGColor) {
    context.setFillColor(color)
    context.addPath(path)
    context.fillPath()
}

func strokeRounded(_ path: CGPath, color: CGColor, width: CGFloat) {
    context.setStrokeColor(color)
    context.setLineWidth(width)
    context.addPath(path)
    context.strokePath()
}

// Minimal midnight background with a focused neon glow.
let backgroundPath = roundedPath(x: 0, y: 0, width: 1024, height: 1024, radius: 224)
context.saveGState()
context.addPath(backgroundPath)
context.clip()
let backgroundGradient = CGGradient(
    colorsSpace: colorSpace,
    colors: [color(0.03, 0.05, 0.12), color(0.10, 0.08, 0.28)] as CFArray,
    locations: [0, 1]
)
context.drawLinearGradient(
    backgroundGradient!,
    start: CGPoint(x: 120, y: 920),
    end: CGPoint(x: 920, y: 100),
    options: []
)
context.restoreGState()

// Single browser frame with a neon outline.
let card = roundedPath(x: 126, y: 132, width: 772, height: 760, radius: 132)
context.saveGState()
context.setShadow(offset: CGSize(width: 0, height: -18), blur: 34, color: color(0.02, 0.03, 0.08, 0.65))
fillRounded(card, color: color(0.06, 0.09, 0.18))
context.restoreGState()
strokeRounded(card, color: color(0.35, 0.92, 0.86, 0.86), width: 22)

// Compact browser header.
context.setStrokeColor(color(0.42, 0.48, 0.72, 0.8))
context.setLineWidth(12)
context.move(to: CGPoint(x: 194, y: 752))
context.addLine(to: CGPoint(x: 830, y: 752))
context.strokePath()
for (index, dotColor) in [color(1.0, 0.38, 0.48), color(1.0, 0.74, 0.22), color(0.30, 0.88, 0.66)].enumerated() {
    context.setFillColor(dotColor)
    context.fillEllipse(in: CGRect(x: 194 + CGFloat(index) * 52, y: 810, width: 28, height: 28))
}

// The peek lens: one ring, one pupil, no extra page decoration.
let lensGradient = CGGradient(
    colorsSpace: colorSpace,
    colors: [color(0.24, 0.95, 0.82), color(0.32, 0.44, 1.0)] as CFArray,
    locations: [0, 1]
)
context.saveGState()
context.addPath(CGPath(ellipseIn: CGRect(x: 290, y: 306, width: 444, height: 444), transform: nil))
context.clip()
context.drawLinearGradient(lensGradient!, start: CGPoint(x: 320, y: 720), end: CGPoint(x: 700, y: 330), options: [])
context.restoreGState()
context.setStrokeColor(color(0.94, 1.0, 1.0, 0.95))
context.setLineWidth(26)
context.strokeEllipse(in: CGRect(x: 328, y: 344, width: 368, height: 368))
context.setFillColor(color(0.04, 0.07, 0.16))
context.fillEllipse(in: CGRect(x: 430, y: 446, width: 164, height: 164))
context.setFillColor(color(1.0, 0.42, 0.56))
context.fillEllipse(in: CGRect(x: 492, y: 508, width: 40, height: 40))

// Small pin accent, kept secondary to the lens.
context.setStrokeColor(color(1.0, 0.46, 0.58, 0.95))
context.setLineWidth(24)
context.setLineCap(.round)
context.move(to: CGPoint(x: 782, y: 614))
context.addLine(to: CGPoint(x: 782, y: 736))
context.strokePath()
context.setFillColor(color(1.0, 0.46, 0.58))
context.fillEllipse(in: CGRect(x: 724, y: 688, width: 116, height: 116))
context.setFillColor(color(0.06, 0.09, 0.18))
context.fillEllipse(in: CGRect(x: 756, y: 720, width: 52, height: 52))

guard let image = context.makeImage(),
      let destination = CGImageDestinationCreateWithURL(outputURL as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    fputs("could not write PNG\n", stderr)
    exit(1)
}
CGImageDestinationAddImage(destination, image, nil)
guard CGImageDestinationFinalize(destination) else {
    fputs("could not finalize PNG\n", stderr)
    exit(1)
}
