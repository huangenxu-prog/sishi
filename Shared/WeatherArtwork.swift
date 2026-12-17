import SwiftUI

struct WeatherArtwork: View {
    let condition: WeatherCondition?
    let compact: Bool
    var body: some View {
        let model = ChineseCalendarEngine.model(for: Date())
        let code = Int(condition?.code ?? "") ?? 0
        let snow = (400...499).contains(code)
        GeometryReader { geometry in
            ZStack {
            SongInkLandscapeView(assetCandidates: snow ? ["art_season_winter"] : model.artworkAssetCandidates,
                                 season: snow ? .winter : model.season, compact: compact)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .clipped()
                .saturation((300...599).contains(code) ? 0.45 : 0.82)
                .brightness((150...153).contains(code) ? -0.08 : 0)
            if (300...399).contains(code) || snow {
                Canvas { ctx, size in
                    for i in 0..<(compact ? 18 : 42) {
                        let x = CGFloat((i * 73 + 23) % 101) / 101 * size.width
                        let y = CGFloat((i * 47 + 11) % 97) / 97 * size.height
                        if snow {
                            ctx.fill(Path(ellipseIn: CGRect(x:x,y:y,width:2,height:2)), with:.color(.white.opacity(0.7)))
                        } else {
                            var line = Path(); line.move(to: CGPoint(x:x,y:y)); line.addLine(to: CGPoint(x:x-3,y:y+9))
                            ctx.stroke(line, with: .color(SiShiTheme.inkMuted.opacity(0.30)), lineWidth: 0.6)
                        }
                    }
                }.allowsHitTesting(false)
            }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }.allowsHitTesting(false)
    }
}
