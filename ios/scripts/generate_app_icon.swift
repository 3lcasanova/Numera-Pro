import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let size = 1024
let width = CGFloat(size)
let height = CGFloat(size)

let colorSpace = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(
    data: nil,
    width: size,
    height: size,
    bitsPerComponent: 8,
    bytesPerRow: size * 4,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
) else {
    fputs("Failed to create CGContext\n", stderr)
    exit(1)
}

// Flip coordinate system so (0,0) is top-left
ctx.translateBy(x: 0, y: height)
ctx.scaleBy(x: 1, y: -1)

func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    CGColor(colorSpace: colorSpace, components: [r / 255.0, g / 255.0, b / 255.0, a])!
}

// 1. Diagonal dark-blue gradient background
let bgColors = [color(37, 99, 235), color(29, 78, 216), color(15, 23, 42)] as CFArray
let bgLocations: [CGFloat] = [0.0, 0.55, 1.0]
if let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: bgLocations) {
    ctx.drawLinearGradient(
        bgGradient,
        start: CGPoint(x: 0, y: 0),
        end: CGPoint(x: width, y: height),
        options: []
    )
}

// 2. Subtle warm gold radial glow at top-right
let glowColors = [color(245, 158, 11, 0.28), color(245, 158, 11, 0.0)] as CFArray
if let glowGradient = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: [0.0, 1.0]) {
    ctx.drawRadialGradient(
        glowGradient,
        startCenter: CGPoint(x: width * 0.82, y: height * 0.16),
        startRadius: 10,
        endCenter: CGPoint(x: width * 0.82, y: height * 0.16),
        endRadius: width * 0.55,
        options: []
    )
}

func roundedRectPath(_ rect: CGRect, radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

// 3. Gold inner frame
ctx.setStrokeColor(color(253, 224, 71, 0.65))
ctx.setLineWidth(10)
ctx.addPath(roundedRectPath(CGRect(x: 54, y: 54, width: width - 108, height: height - 108), radius: 175))
ctx.strokePath()

// 4. Calculator body
let bodyRect = CGRect(x: 220, y: 165, width: 584, height: 694)
ctx.setFillColor(color(14, 21, 36))
ctx.addPath(roundedRectPath(bodyRect, radius: 72))
ctx.fillPath()

ctx.setStrokeColor(color(255, 255, 255, 0.92))
ctx.setLineWidth(18)
ctx.addPath(roundedRectPath(bodyRect, radius: 72))
ctx.strokePath()

// 5. Display screen
let displayRect = CGRect(x: 280, y: 228, width: 464, height: 144)
ctx.setFillColor(color(24, 37, 64))
ctx.addPath(roundedRectPath(displayRect, radius: 34))
ctx.fillPath()

ctx.setStrokeColor(color(56, 189, 248))
ctx.setLineWidth(8)
ctx.addPath(roundedRectPath(displayRect, radius: 34))
ctx.strokePath()

// Gold accent bar in display
ctx.setFillColor(color(253, 224, 71))
ctx.addPath(roundedRectPath(CGRect(x: 460, y: 285, width: 244, height: 30), radius: 15))
ctx.fillPath()

// 6. 3x3 keypad buttons
let cols: [CGFloat] = [285, 444, 603]
let rows: [CGFloat] = [428, 560, 692]
let bw: CGFloat = 134
let bh: CGFloat = 104

for (rIdx, ry) in rows.enumerated() {
    for (cIdx, cx) in cols.enumerated() {
        if rIdx == 2 && cIdx >= 1 { continue }
        ctx.setFillColor(cIdx < 2 ? color(30, 46, 78) : color(42, 68, 122))
        ctx.addPath(roundedRectPath(CGRect(x: cx, y: ry, width: bw, height: bh), radius: 28))
        ctx.fillPath()
    }
}

// 7. Wide gold '=' button
let eqRect = CGRect(x: cols[1], y: rows[2], width: (cols[2] + bw) - cols[1], height: bh)
ctx.setFillColor(color(245, 158, 11))
ctx.addPath(roundedRectPath(eqRect, radius: 28))
ctx.fillPath()

ctx.setFillColor(color(11, 14, 20))
ctx.addPath(roundedRectPath(CGRect(x: 525, y: 722, width: 127, height: 16), radius: 8))
ctx.fillPath()
ctx.addPath(roundedRectPath(CGRect(x: 525, y: 752, width: 127, height: 16), radius: 8))
ctx.fillPath()

guard let image = ctx.makeImage() else {
    fputs("Failed to render CGImage\n", stderr)
    exit(1)
}

let outURL = URL(fileURLWithPath: "ios/App/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png")
guard let dest = CGImageDestinationCreateWithURL(outURL as CFURL, UTType.png.identifier as CFString, 1, nil) else {
    fputs("Failed to create CGImageDestination\n", stderr)
    exit(1)
}
CGImageDestinationAddImage(dest, image, nil)
guard CGImageDestinationFinalize(dest) else {
    fputs("Failed to write PNG\n", stderr)
    exit(1)
}
print("Generated opaque 1024x1024 AppIcon at \(outURL.path)")
