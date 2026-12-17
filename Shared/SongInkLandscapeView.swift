import SwiftUI
import UIKit

/// Loads high-resolution ink-wash artwork from Assets.xcassets in priority order:
/// 1. Traditional Festival (e.g. art_festival_chunjie, art_festival_zhongqiu)
/// 2. 24 Solar Terms (e.g. art_term_daxue, art_term_qingming)
/// 3. Season fallback (art_season_winter, etc.)
/// 4. Subtle minimalist ink-wash horizon fallback if no image asset is bundled yet.
public struct SongInkLandscapeView: View {
    public let assetCandidates: [String]
    public let season: SiShiSeason
    public var compact: Bool = false

    public init(assetCandidates: [String], season: SiShiSeason, compact: Bool = false) {
        self.assetCandidates = assetCandidates
        self.season = season
        self.compact = compact
    }

    private var resolvedImage: UIImage? {
        for key in assetCandidates {
            if let img = UIImage(named: key) {
                return img
            }
        }
        return nil
    }

    public var body: some View {
        Group {
            if let uiImage = resolvedImage {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .clipped()
                    .mask(topFadeMask)
            } else {
                fallbackMinimalHorizon
                    .mask(topFadeMask)
            }
        }
        .allowsHitTesting(false)
    }

    private var topFadeMask: some View {
        LinearGradient(
            stops: [
                .init(color: .clear, location: 0.0),
                .init(color: .black.opacity(0.65), location: 0.16),
                .init(color: .black, location: 0.36),
                .init(color: .black, location: 1.0)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var fallbackMinimalHorizon: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let farInk = Color(red: 0.66, green: 0.72, blue: 0.73)
            let midInk = Color(red: 0.48, green: 0.55, blue: 0.57)

            var farHill = Path()
            farHill.move(to: CGPoint(x: 0, y: h * 0.62))
            farHill.addCurve(
                to: CGPoint(x: w * 0.42, y: h * 0.28),
                control1: CGPoint(x: w * 0.16, y: h * 0.48),
                control2: CGPoint(x: w * 0.28, y: h * 0.24)
            )
            farHill.addCurve(
                to: CGPoint(x: w, y: h * 0.42),
                control1: CGPoint(x: w * 0.62, y: h * 0.34),
                control2: CGPoint(x: w * 0.80, y: h * 0.48)
            )
            farHill.addLine(to: CGPoint(x: w, y: h))
            farHill.addLine(to: CGPoint(x: 0, y: h))
            farHill.closeSubpath()

            context.fill(
                farHill,
                with: .linearGradient(
                    Gradient(colors: [farInk.opacity(0.28), farInk.opacity(0.05)]),
                    startPoint: CGPoint(x: w * 0.5, y: h * 0.24),
                    endPoint: CGPoint(x: w * 0.5, y: h)
                )
            )

            let waterRect = CGRect(x: 0, y: h * 0.60, width: w, height: h * 0.40)
            context.fill(
                Path(waterRect),
                with: .linearGradient(
                    Gradient(colors: [midInk.opacity(0.02), midInk.opacity(0.16)]),
                    startPoint: CGPoint(x: w * 0.5, y: h * 0.60),
                    endPoint: CGPoint(x: w * 0.5, y: h)
                )
            )
        }
    }
}
