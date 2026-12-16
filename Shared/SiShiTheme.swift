import SwiftUI

public enum SiShiTheme {
    // Cool-toned celadon-mist xuan paper palette (strictly light mode, cool minimalist)
    public static let paperBase      = Color(red: 0.929, green: 0.941, blue: 0.937) // #EDF0EF
    public static let paperHighlight = Color(red: 0.953, green: 0.961, blue: 0.957) // #F3F5F4
    public static let inkPrimary     = Color(red: 0.094, green: 0.110, blue: 0.118) // #181C1E Pine-soot ink
    public static let inkSecondary   = Color(red: 0.302, green: 0.341, blue: 0.353) // #4D575A Slate ink
    public static let inkMuted       = Color(red: 0.510, green: 0.549, blue: 0.561) // #828C8F Mist ink
    public static let hairline       = Color(red: 0.720, green: 0.755, blue: 0.765).opacity(0.65)
    public static let vermilionSeal  = Color(red: 0.678, green: 0.220, blue: 0.196) // #AD3832 Restrained seal red

    public static func serifFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    public static func songFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        // Songti SC is built into iOS; gracefully falls back to system serif if needed
        let name: String
        switch weight {
        case .bold, .semibold, .heavy:
            name = "Songti SC Bold"
        case .light, .thin, .ultraLight:
            name = "Songti SC Light"
        default:
            name = "Songti SC Regular"
        }
        return Font.custom(name, size: size)
    }
}

/// Renders Chinese text strictly vertically (one character per row, preserving spaces)
public struct VerticalChineseText: View {
    public let text: String
    public let font: Font
    public let color: Color
    public let lineSpacing: CGFloat

    public init(_ text: String, font: Font, color: Color, lineSpacing: CGFloat = 2) {
        self.text = text
        self.font = font
        self.color = color
        self.lineSpacing = lineSpacing
    }

    public var body: some View {
        VStack(spacing: lineSpacing) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, ch in
                if ch == " " {
                    Spacer().frame(height: 6)
                } else {
                    Text(String(ch))
                        .font(font)
                        .foregroundStyle(color)
                }
            }
        }
    }
}

/// Restrained Vermilion Square Seal ("春" / "夏" / "秋" / "冬")
public struct SeasonSealView: View {
    public let season: SiShiSeason
    public var size: CGFloat = 20

    public init(season: SiShiSeason, size: CGFloat = 20) {
        self.season = season
        self.size = size
    }

    public var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 3.5, style: .continuous)
                .fill(SiShiTheme.vermilionSeal)
            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                .strokeBorder(SiShiTheme.paperBase.opacity(0.65), lineWidth: 0.7)
                .padding(1.8)
            Text(season.rawValue)
                .font(SiShiTheme.songFont(size: size * 0.62, weight: .bold))
                .foregroundStyle(SiShiTheme.paperHighlight)
        }
        .frame(width: size, height: size)
    }
}

/// Subtle Xuan paper background with procedural mineral fiber grain
public struct XuanPaperBackground: View {
    public init() {}

    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [SiShiTheme.paperHighlight, SiShiTheme.paperBase],
                startPoint: .top,
                endPoint: .bottom
            )
            Canvas { context, size in
                // Deterministic delicate paper grain specks
                var seed: UInt64 = 0x5151_2026
                func nextRand() -> Double {
                    seed = seed &* 6364136223846793005 &+ 1442695040888963407
                    return Double((seed >> 33) & 0xFFFF) / 65535.0
                }
                let count = min(420, Int((size.width * size.height) / 900))
                for _ in 0..<count {
                    let x = nextRand() * size.width
                    let y = nextRand() * size.height
                    let w = 0.8 + nextRand() * 2.2
                    let h = 0.6 + nextRand() * 0.8
                    let opacity = 0.015 + nextRand() * 0.025
                    context.fill(
                        Path(CGRect(x: x, y: y, width: w, height: h)),
                        with: .color(SiShiTheme.inkSecondary.opacity(opacity))
                    )
                }
            }
            .allowsHitTesting(false)
        }
        .ignoresSafeArea()
    }
}
