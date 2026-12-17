import SwiftUI
import UIKit

public enum SiShiTheme {
    public static let paperBase      = Color(red: 0.929, green: 0.941, blue: 0.937) // #EDF0EF
    public static let paperHighlight = Color(red: 0.953, green: 0.961, blue: 0.957) // #F3F5F4
    public static let inkPrimary     = Color(red: 0.094, green: 0.110, blue: 0.118) // #181C1E
    public static let inkSecondary   = Color(red: 0.302, green: 0.341, blue: 0.353) // #4D575A
    public static let inkMuted       = Color(red: 0.510, green: 0.549, blue: 0.561) // #828C8F
    public static let hairline       = Color(red: 0.720, green: 0.755, blue: 0.765).opacity(0.65)
    public static let vermilionSeal  = Color(red: 0.678, green: 0.220, blue: 0.196) // #AD3832

    public static func serifFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    /// Uses real iOS built-in Songti SC PostScript names (STSongti-SC-Regular / Light / Bold)
    public static func songFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let candidates: [String]
        switch weight {
        case .bold, .semibold, .heavy:
            candidates = ["STSongti-SC-Bold", "SongtiSC-Bold", "STSong"]
        case .light, .thin, .ultraLight:
            candidates = ["STSongti-SC-Light", "SongtiSC-Light", "STSong"]
        default:
            candidates = ["STSongti-SC-Regular", "SongtiSC-Regular", "STSong"]
        }
        for name in candidates {
            if UIFont(name: name, size: size) != nil {
                return Font.custom(name, size: size)
            }
        }
        return .system(size: size, weight: weight, design: .serif)
    }
}

public struct VerticalChineseText: View {
    public let text: String
    public let font: Font
    public let color: Color
    public let lineSpacing: CGFloat

    public init(_ text: String, font: Font, color: Color, lineSpacing: CGFloat = 1.5) {
        self.text = text
        self.font = font
        self.color = color
        self.lineSpacing = lineSpacing
    }

    public var body: some View {
        VStack(spacing: lineSpacing) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, ch in
                if ch == " " {
                    Spacer().frame(height: 5)
                } else {
                    Text(String(ch))
                        .font(font)
                        .foregroundStyle(color)
                }
            }
        }
    }
}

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
                var seed: UInt64 = 0x5151_2026
                func nextRand() -> Double {
                    seed = seed &* 6364136223846793005 &+ 1442695040888963407
                    return Double((seed >> 33) & 0xFFFF) / 65535.0
                }
                let count = min(400, Int((size.width * size.height) / 950))
                for _ in 0..<count {
                    let x = nextRand() * size.width
                    let y = nextRand() * size.height
                    let w = 0.8 + nextRand() * 2.0
                    let h = 0.6 + nextRand() * 0.8
                    let opacity = 0.014 + nextRand() * 0.022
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
