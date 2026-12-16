import SwiftUI

struct CalendarPageView: View {
    let date: Date
    let onSelectDateTap: () -> Void
    let onReturnTodayTap: () -> Void

    @State private var showCapsuleMenu = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let model = ChineseCalendarEngine.model(for: date, referenceNow: context.date)
            pageContent(model: model)
        }
    }

    @ViewBuilder
    private func pageContent(model: SiShiDayModel) -> some View {
        ZStack(alignment: .bottom) {
            XuanPaperBackground()

            // Bottom ink-wash landscape anchored cleanly to bottom edge
            VStack {
                Spacer()
                SongInkLandscapeView(season: model.season, compact: false)
                    .frame(height: 220)
            }
            .ignoresSafeArea(edges: .bottom)

            // Main Song-edition vertical & horizontal editorial layout
            VStack(spacing: 0) {
                // 1. Top Header: "十二月 · 星期三" centered + subtle "2026" at top-left
                VStack(spacing: 14) {
                    Text(model.monthWeekdayString)
                        .font(SiShiTheme.songFont(size: 20, weight: .regular))
                        .tracking(2.5)
                        .foregroundStyle(SiShiTheme.inkPrimary)
                        .padding(.top, 22)

                    HStack {
                        Text(model.yearString)
                            .font(SiShiTheme.serifFont(size: 12, weight: .regular))
                            .tracking(1.2)
                            .foregroundStyle(SiShiTheme.inkMuted)
                        Spacer()
                    }
                    .padding(.bottom, -8)

                    Rectangle()
                        .fill(SiShiTheme.hairline)
                        .frame(height: 0.6)
                }
                .padding(.horizontal, 28)

                // 2. Middle Core Split: Left (16 + 巳时五刻) | Right (Vertical Four Pillars & Solar Term)
                HStack(alignment: .center, spacing: 0) {
                    // Left Column (50%)
                    VStack(spacing: 12) {
                        Text(model.dayNumberString)
                            .font(SiShiTheme.serifFont(size: 122, weight: .regular))
                            .foregroundStyle(SiShiTheme.inkPrimary)
                            .minimumScaleFactor(0.75)
                            .lineLimit(1)

                        Text(model.shichenKeString)
                            .font(SiShiTheme.songFont(size: 17, weight: .regular))
                            .tracking(5)
                            .foregroundStyle(SiShiTheme.inkMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.trailing, 8)

                    // Center Hairline Vertical Rule
                    Rectangle()
                        .fill(SiShiTheme.hairline)
                        .frame(width: 0.6, height: 245)

                    // Right Column (50%): 3 Vertical Chinese Columns (Left-to-Right visually = Solar Term | Four Pillars | Lunar Date)
                    HStack(alignment: .top, spacing: 18) {
                        // Leftmost vertical column: Solar Term badge + countdown + Vermilion Seal
                        VStack(spacing: 10) {
                            VerticalChineseText(
                                model.solarTermName,
                                font: SiShiTheme.songFont(size: 15, weight: .regular),
                                color: SiShiTheme.inkPrimary,
                                lineSpacing: 1
                            )
                            .padding(.vertical, 6)
                            .padding(.horizontal, 5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .strokeBorder(SiShiTheme.inkMuted.opacity(0.65), lineWidth: 0.8)
                            )

                            Circle()
                                .fill(SiShiTheme.inkMuted)
                                .frame(width: 3, height: 3)

                            VerticalChineseText(
                                model.solarTermCountdown,
                                font: SiShiTheme.songFont(size: 14, weight: .regular),
                                color: SiShiTheme.inkSecondary,
                                lineSpacing: 1.5
                            )

                            SeasonSealView(season: model.season, size: 20)
                                .padding(.top, 4)
                        }

                        // Middle vertical column: Four Pillars (丙午年 庚子月 甲子日 己巳时)
                        VerticalChineseText(
                            model.fourPillarsCompact,
                            font: SiShiTheme.songFont(size: 14.5, weight: .regular),
                            color: SiShiTheme.inkSecondary,
                            lineSpacing: 1.2
                        )
                        .padding(.top, 4)

                        // Rightmost vertical column: Lunar Date (冬月初八)
                        VerticalChineseText(
                            model.lunarDateString,
                            font: SiShiTheme.songFont(size: 26, weight: .regular),
                            color: SiShiTheme.inkPrimary,
                            lineSpacing: 3
                        )
                        .padding(.top, 2)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.leading, 8)
                }
                .padding(.vertical, 34)
                .padding(.horizontal, 24)

                // Middle-Bottom Hairline Divider
                Rectangle()
                    .fill(SiShiTheme.hairline)
                    .frame(height: 0.6)
                    .padding(.horizontal, 28)

                // 3. Bottom Poetic Section
                VStack(spacing: 10) {
                    Text(model.poem.line1)
                        .font(SiShiTheme.songFont(size: 24, weight: .regular))
                        .tracking(2)
                        .foregroundStyle(SiShiTheme.inkPrimary)

                    Text(model.poem.line2)
                        .font(SiShiTheme.songFont(size: 24, weight: .regular))
                        .tracking(2)
                        .foregroundStyle(SiShiTheme.inkPrimary)

                    Text(model.poem.attribution)
                        .font(SiShiTheme.songFont(size: 13.5, weight: .regular))
                        .tracking(1.2)
                        .foregroundStyle(SiShiTheme.inkMuted)
                        .padding(.top, 4)
                }
                .padding(.top, 38)

                Spacer()

                // 4. Bottom Whisper Hint & Expandable Bottom-Right Capsule Menu
                ZStack {
                    Text("— 左右滑动 翻阅四时 —")
                        .font(SiShiTheme.songFont(size: 11.5, weight: .regular))
                        .tracking(1.5)
                        .foregroundStyle(SiShiTheme.inkMuted.opacity(0.85))

                    HStack {
                        Spacer()
                        HStack(spacing: 10) {
                            if showCapsuleMenu {
                                if !model.isToday {
                                    Button("今日") {
                                        withAnimation(.easeInOut(duration: 0.22)) {
                                            showCapsuleMenu = false
                                        }
                                        onReturnTodayTap()
                                    }
                                    .font(SiShiTheme.songFont(size: 13, weight: .regular))
                                    .foregroundStyle(SiShiTheme.inkPrimary)
                                    .padding(.leading, 12)
                                }

                                Button("择日") {
                                    withAnimation(.easeInOut(duration: 0.22)) {
                                        showCapsuleMenu = false
                                    }
                                    onSelectDateTap()
                                }
                                .font(SiShiTheme.songFont(size: 13, weight: .regular))
                                .foregroundStyle(SiShiTheme.inkPrimary)
                                .padding(.leading, model.isToday ? 12 : 4)
                            }

                            Button {
                                withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) {
                                    showCapsuleMenu.toggle()
                                }
                            } label: {
                                Image(systemName: showCapsuleMenu ? "xmark" : "ellipsis")
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(SiShiTheme.inkSecondary)
                                    .frame(width: 38, height: 28)
                            }
                        }
                        .background(
                            Capsule(style: .continuous)
                                .fill(SiShiTheme.paperHighlight.opacity(0.88))
                                .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 2)
                        )
                        .overlay(
                            Capsule(style: .continuous)
                                .strokeBorder(SiShiTheme.hairline, lineWidth: 0.7)
                        )
                    }
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 16)
            }
        }
    }
}
