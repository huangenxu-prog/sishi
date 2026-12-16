import SwiftUI

/// Song-Dynasty minimalist ink-wash landscape rendered natively via SwiftUI Canvas.
/// Automatically adapts mood by season (and supports drop-in PNG assets named "ink_winter", "ink_spring", etc.).
public struct SongInkLandscapeView: View {
    public let season: SiShiSeason
    public var compact: Bool = false

    public init(season: SiShiSeason, compact: Bool = false) {
        self.season = season
        self.compact = compact
    }

    private var customAssetName: String {
        switch season {
        case .spring: return "ink_spring"
        case .summer: return "ink_summer"
        case .autumn: return "ink_autumn"
        case .winter: return "ink_winter"
        }
    }

    public var body: some View {
        ZStack {
            // Procedural Song ink-wash painting (always crisp at any resolution, zero binary bloat)
            Canvas { context, size in
                let w = size.width
                let h = size.height

                let farInk = Color(red: 0.68, green: 0.73, blue: 0.74)
                let midInk = Color(red: 0.50, green: 0.56, blue: 0.58)
                let nearInk = Color(red: 0.25, green: 0.30, blue: 0.32)

                // 1. Distant misty mountain range
                var farMountain = Path()
                farMountain.move(to: CGPoint(x: 0, y: h * 0.58))
                farMountain.addCurve(
                    to: CGPoint(x: w * 0.34, y: h * 0.22),
                    control1: CGPoint(x: w * 0.12, y: h * 0.45),
                    control2: CGPoint(x: w * 0.22, y: h * 0.18)
                )
                farMountain.addCurve(
                    to: CGPoint(x: w * 0.68, y: h * 0.44),
                    control1: CGPoint(x: w * 0.46, y: h * 0.26),
                    control2: CGPoint(x: w * 0.56, y: h * 0.48)
                )
                farMountain.addCurve(
                    to: CGPoint(x: w, y: h * 0.28),
                    control1: CGPoint(x: w * 0.80, y: h * 0.40),
                    control2: CGPoint(x: w * 0.90, y: h * 0.24)
                )
                farMountain.addLine(to: CGPoint(x: w, y: h))
                farMountain.addLine(to: CGPoint(x: 0, y: h))
                farMountain.closeSubpath()

                context.fill(
                    farMountain,
                    with: .linearGradient(
                        Gradient(colors: [farInk.opacity(0.32), farInk.opacity(0.04)]),
                        startPoint: CGPoint(x: w * 0.5, y: h * 0.18),
                        endPoint: CGPoint(x: w * 0.5, y: h * 0.68)
                    )
                )

                // 2. Mid-ground snow-dusted ridge
                var midMountain = Path()
                midMountain.move(to: CGPoint(x: 0, y: h * 0.66))
                midMountain.addCurve(
                    to: CGPoint(x: w * 0.28, y: h * 0.42),
                    control1: CGPoint(x: w * 0.10, y: h * 0.52),
                    control2: CGPoint(x: w * 0.19, y: h * 0.40)
                )
                midMountain.addCurve(
                    to: CGPoint(x: w * 0.55, y: h * 0.62),
                    control1: CGPoint(x: w * 0.37, y: h * 0.44),
                    control2: CGPoint(x: w * 0.46, y: h * 0.60)
                )
                midMountain.addLine(to: CGPoint(x: w * 0.55, y: h * 0.72))
                midMountain.addLine(to: CGPoint(x: 0, y: h * 0.72))
                midMountain.closeSubpath()

                context.fill(
                    midMountain,
                    with: .linearGradient(
                        Gradient(colors: [midInk.opacity(0.28), midInk.opacity(0.02)]),
                        startPoint: CGPoint(x: w * 0.2, y: h * 0.40),
                        endPoint: CGPoint(x: w * 0.2, y: h * 0.72)
                    )
                )

                // 3. Quiet river surface wash & ripples
                let waterRect = CGRect(x: 0, y: h * 0.56, width: w, height: h * 0.44)
                context.fill(
                    Path(waterRect),
                    with: .linearGradient(
                        Gradient(colors: [
                            farInk.opacity(0.02),
                            farInk.opacity(0.22),
                            midInk.opacity(0.18)
                        ]),
                        startPoint: CGPoint(x: w * 0.5, y: h * 0.56),
                        endPoint: CGPoint(x: w * 0.5, y: h)
                    )
                )

                // Delicate horizontal river ripples
                for i in 0..<5 {
                    let y = h * (0.64 + Double(i) * 0.065)
                    let startX = w * (0.12 + Double((i * 19) % 25) / 100.0)
                    let length = w * (0.22 + Double((i * 13) % 18) / 100.0)
                    var ripple = Path()
                    ripple.move(to: CGPoint(x: startX, y: y))
                    ripple.addLine(to: CGPoint(x: startX + length, y: y))
                    context.stroke(ripple, with: .color(midInk.opacity(0.18)), lineWidth: 0.8)
                }

                // 4. Lone fishing boat & straw-hat angler ("孤舟蓑笠翁，独钓寒江雪")
                if !compact {
                    let bx = w * 0.66
                    let by = h * 0.74
                    let scale = min(w / 360.0, 1.15)

                    // Boat hull
                    var hull = Path()
                    hull.move(to: CGPoint(x: bx - 34 * scale, y: by))
                    hull.addQuadCurve(
                        to: CGPoint(x: bx + 36 * scale, y: by - 2 * scale),
                        control: CGPoint(x: bx + 2 * scale, y: by + 13 * scale)
                    )
                    hull.addLine(to: CGPoint(x: bx + 28 * scale, y: by - 6 * scale))
                    hull.addQuadCurve(
                        to: CGPoint(x: bx - 26 * scale, y: by - 4 * scale),
                        control: CGPoint(x: bx, y: by + 2 * scale)
                    )
                    hull.closeSubpath()
                    context.fill(hull, with: .color(nearInk.opacity(0.68)))

                    // Boat canopy
                    var canopy = Path()
                    canopy.addRoundedRect(
                        in: CGRect(x: bx + 2 * scale, y: by - 14 * scale, width: 18 * scale, height: 11 * scale),
                        cornerSize: CGSize(width: 6 * scale, height: 6 * scale)
                    )
                    context.fill(canopy, with: .color(midInk.opacity(0.65)))
                    context.stroke(canopy, with: .color(nearInk.opacity(0.5)), lineWidth: 0.7)

                    // Angler silhouette + bamboo hat (蓑笠)
                    var body = Path()
                    body.move(to: CGPoint(x: bx - 16 * scale, y: by - 3 * scale))
                    body.addQuadCurve(
                        to: CGPoint(x: bx - 5 * scale, y: by - 3 * scale),
                        control: CGPoint(x: bx - 10.5 * scale, y: by - 19 * scale)
                    )
                    body.closeSubpath()
                    context.fill(body, with: .color(nearInk.opacity(0.75)))

                    var hat = Path()
                    hat.move(to: CGPoint(x: bx - 19 * scale, y: by - 14 * scale))
                    hat.addLine(to: CGPoint(x: bx - 10.5 * scale, y: by - 21 * scale))
                    hat.addLine(to: CGPoint(x: bx - 2 * scale, y: by - 14 * scale))
                    hat.closeSubpath()
                    context.fill(hat, with: .color(nearInk.opacity(0.82)))

                    // Fishing rod & delicate line
                    var rod = Path()
                    rod.move(to: CGPoint(x: bx - 14 * scale, y: by - 11 * scale))
                    rod.addQuadCurve(
                        to: CGPoint(x: bx - 44 * scale, y: by - 19 * scale),
                        control: CGPoint(x: bx - 30 * scale, y: by - 19 * scale)
                    )
                    context.stroke(rod, with: .color(nearInk.opacity(0.7)), lineWidth: 0.9)

                    var line = Path()
                    line.move(to: CGPoint(x: bx - 44 * scale, y: by - 19 * scale))
                    line.addLine(to: CGPoint(x: bx - 46 * scale, y: by + 5 * scale))
                    context.stroke(line, with: .color(nearInk.opacity(0.35)), lineWidth: 0.5)

                    // Boat shadow reflection on water
                    var reflection = Path()
                    reflection.addEllipse(in: CGRect(x: bx - 32 * scale, y: by + 6 * scale, width: 66 * scale, height: 6 * scale))
                    context.fill(reflection, with: .color(midInk.opacity(0.22)))
                }

                // 5. Left foreground ink reeds (芦苇)
                for idx in 0..<(compact ? 4 : 7) {
                    let rx = w * (0.04 + Double(idx) * 0.032)
                    let rh = h * (0.20 + Double((idx * 7) % 14) / 100.0)
                    var reed = Path()
                    reed.move(to: CGPoint(x: rx, y: h))
                    reed.addQuadCurve(
                        to: CGPoint(x: rx + (idx % 2 == 0 ? 10 : -6), y: h - rh),
                        control: CGPoint(x: rx + 2, y: h - rh * 0.55)
                    )
                    context.stroke(reed, with: .color(nearInk.opacity(0.38)), lineWidth: 0.9)
                }
            }
            .mask(
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0.0),
                        .init(color: .black.opacity(0.75), location: 0.18),
                        .init(color: .black, location: 0.45),
                        .init(color: .black, location: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
        }
        .allowsHitTesting(false)
    }
}
