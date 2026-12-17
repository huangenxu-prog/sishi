import WidgetKit
import SwiftUI

struct SiShiEntry: TimelineEntry {
    let date: Date
    let model: SiShiDayModel
}

struct SiShiProvider: TimelineProvider {
    func placeholder(in context: Context) -> SiShiEntry {
        let now = Date()
        return SiShiEntry(date: now, model: ChineseCalendarEngine.model(for: now, referenceNow: now))
    }

    func getSnapshot(in context: Context, completion: @escaping (SiShiEntry) -> Void) {
        let now = Date()
        completion(SiShiEntry(date: now, model: ChineseCalendarEngine.model(for: now, referenceNow: now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SiShiEntry>) -> Void) {
        let now = Date()
        let calendar = Calendar(identifier: .gregorian)
        var entries: [SiShiEntry] = []

        let minute = calendar.component(.minute, from: now)
        let nextQuarterOffset = 15 - (minute % 15)
        let firstQuarter = calendar.date(byAdding: .minute, value: nextQuarterOffset, to: now) ?? now

        entries.append(SiShiEntry(date: now, model: ChineseCalendarEngine.model(for: now, referenceNow: now)))
        for step in 0..<24 {
            if let tick = calendar.date(byAdding: .minute, value: step * 15, to: firstQuarter) {
                entries.append(SiShiEntry(date: tick, model: ChineseCalendarEngine.model(for: tick, referenceNow: tick)))
            }
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct SiShiWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: SiShiEntry

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
        default:
            mediumWidget
        }
    }

    private var smallWidget: some View {
        ZStack(alignment: .bottom) {
            SongInkLandscapeView(
                assetCandidates: entry.model.artworkAssetCandidates,
                season: entry.model.season,
                compact: true
            )
            .frame(height: 52)
            .opacity(0.85)

            VStack(alignment: .leading, spacing: 0) {
                Text(entry.model.monthWeekdayString)
                    .font(SiShiTheme.songFont(size: 11.5, weight: .regular))
                    .tracking(1)
                    .foregroundStyle(SiShiTheme.inkPrimary)
                    .padding(.top, 2)

                Spacer(minLength: 4)

                HStack(alignment: .center, spacing: 0) {
                    Text(entry.model.dayNumberString)
                        .font(SiShiTheme.serifFont(size: 56, weight: .regular))
                        .foregroundStyle(SiShiTheme.inkPrimary)
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    HStack(alignment: .bottom, spacing: 6) {
                        SeasonSealView(season: entry.model.season, size: 15)
                            .padding(.bottom, 2)

                        VerticalChineseText(
                            entry.model.lunarDateString,
                            font: SiShiTheme.songFont(size: 15, weight: .regular),
                            color: SiShiTheme.inkPrimary,
                            lineSpacing: 0.5
                        )
                    }
                }
                Spacer(minLength: 8)
            }
            .padding(14)
        }
    }

    private var mediumWidget: some View {
        ZStack(alignment: .bottomTrailing) {
            HStack {
                Spacer()
                SongInkLandscapeView(
                    assetCandidates: entry.model.artworkAssetCandidates,
                    season: entry.model.season,
                    compact: false
                )
                .frame(width: 180, height: 82)
                .opacity(0.88)
            }

            HStack(spacing: 0) {
                VStack(spacing: 2) {
                    Text(entry.model.monthWeekdayString)
                        .font(SiShiTheme.songFont(size: 12.5, weight: .regular))
                        .tracking(1.2)
                        .foregroundStyle(SiShiTheme.inkPrimary)

                    Text(entry.model.dayNumberString)
                        .font(SiShiTheme.serifFont(size: 62, weight: .regular))
                        .foregroundStyle(SiShiTheme.inkPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)

                    Text(entry.model.shichenKeString)
                        .font(SiShiTheme.songFont(size: 11.5, weight: .regular))
                        .tracking(2.5)
                        .foregroundStyle(SiShiTheme.inkMuted)
                }
                .frame(maxWidth: .infinity)

                Rectangle()
                    .fill(SiShiTheme.hairline)
                    .frame(width: 0.6, height: 112)

                HStack(alignment: .top, spacing: 11) {
                    VStack(spacing: 8) {
                        VerticalChineseText(
                            entry.model.badgeTitle,
                            font: SiShiTheme.songFont(size: 11.5, weight: .regular),
                            color: entry.model.festival != nil ? SiShiTheme.vermilionSeal : SiShiTheme.inkPrimary,
                            lineSpacing: 0.5
                        )
                        .padding(.vertical, 4)
                        .padding(.horizontal, 4)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4.5, style: .continuous)
                                .strokeBorder(
                                    (entry.model.festival != nil ? SiShiTheme.vermilionSeal : SiShiTheme.inkMuted).opacity(0.65),
                                    lineWidth: 0.7
                                )
                        )

                        SeasonSealView(season: entry.model.season, size: 15)
                    }

                    VerticalChineseText(
                        entry.model.threePillarsCompact,
                        font: SiShiTheme.songFont(size: 10.5, weight: .regular),
                        color: SiShiTheme.inkSecondary,
                        lineSpacing: 0.2
                    )

                    VerticalChineseText(
                        entry.model.lunarDateString,
                        font: SiShiTheme.songFont(size: 18, weight: .regular),
                        color: SiShiTheme.inkPrimary,
                        lineSpacing: 1
                    )
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 6)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 10)
        }
    }
}

@main
struct SiShiWidgetBundle: WidgetBundle {
    var body: some Widget {
        SiShiWidget()
        SiShiLiveWeatherWidget()
        SiShiCombinedWeatherWidget()
    }
}

struct SiShiWidget: Widget {
    let kind: String = "SiShiWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SiShiProvider()) { entry in
            SiShiWidgetEntryView(entry: entry)
                .widgetURL(URL(string: "sishi://calendar"))
                .containerBackground(for: .widget) {
                    XuanPaperBackground()
                }
        }
        .configurationDisplayName("四时")
        .description("宋式极简台历，随二十四节气与传统节日流转诗画。")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}
