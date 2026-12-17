import SwiftUI

struct CalendarPageView: View {
    let date: Date
    let onSelectDateTap: () -> Void
    let onReturnTodayTap: () -> Void

    @State private var showCapsuleMenu = false
    @State private var showSwipeHint = false
    @AppStorage("sishi.hasSeenSwipeHint") private var hasSeenSwipeHint = false

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            let model = ChineseCalendarEngine.model(for: date, referenceNow: context.date)
            pageContent(model: model)
        }
    }

    private func poeticSection(model: SiShiDayModel, fontSize: CGFloat, spacing: CGFloat, top: CGFloat) -> some View {
        VStack(spacing: spacing) {
            ForEach(Array(model.poem.lines.enumerated()), id: \.offset) { entry in
                Text(entry.element)
                    .font(SiShiTheme.songFont(size: fontSize, weight: .regular))
                    .tracking(2)
                    .foregroundStyle(SiShiTheme.inkPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
            Text(model.poem.attribution)
                .font(SiShiTheme.songFont(size: 13, weight: .regular))
                .tracking(1.2)
                .foregroundStyle(SiShiTheme.inkMuted)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.75)
                .padding(.top, 3)
        }
        .padding(.top, top)
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private func pageContent(model: SiShiDayModel) -> some View {
        ZStack(alignment: .bottom) {
            XuanPaperBackground()

            // Bottom ink-wash artwork (Festival > 24 Solar Term > Season)
            GeometryReader { geometry in
                VStack(spacing: 0) {
                    Spacer(minLength: 0)
                    SongInkLandscapeView(
                        assetCandidates: model.artworkAssetCandidates,
                        season: model.season,
                        compact: false
                    )
                    .frame(width: geometry.size.width,
                           height: min(geometry.size.height * 0.50, 420))
                    .clipped()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .ignoresSafeArea(edges: .bottom)
            .allowsHitTesting(false)

            // Main content respects top Dynamic Island safe area cleanly
            VStack(spacing: 0) {
                // 1. Top Header
                VStack(spacing: 12) {
                    Text(model.monthWeekdayString)
                        .font(SiShiTheme.songFont(size: 19, weight: .regular))
                        .tracking(2.5)
                        .foregroundStyle(SiShiTheme.inkPrimary)
                        .padding(.top, 10)

                    HStack {
                        Text(model.yearString)
                            .font(SiShiTheme.serifFont(size: 11.5, weight: .regular))
                            .tracking(1.2)
                            .foregroundStyle(SiShiTheme.inkMuted)
                        Spacer()
                    }
                    .padding(.bottom, -6)

                    Rectangle()
                        .fill(SiShiTheme.hairline)
                        .frame(height: 0.6)
                }
                .padding(.horizontal, 28)

                // 2. Middle Core Split
                HStack(alignment: .center, spacing: 0) {
                    // Left Column (48%): Monumental Day + Quiet Shichen
                    VStack(spacing: 10) {
                        Text(model.dayNumberString)
                            .font(SiShiTheme.serifFont(size: 116, weight: .regular))
                            .foregroundStyle(SiShiTheme.inkPrimary)
                            .minimumScaleFactor(0.7)
                            .lineLimit(1)

                        Text(model.shichenKeString)
                            .font(SiShiTheme.songFont(size: 16, weight: .regular))
                            .tracking(4.5)
                            .foregroundStyle(SiShiTheme.inkMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.trailing, 6)

                    // Center Vertical Hairline
                    Rectangle()
                        .fill(SiShiTheme.hairline)
                        .frame(width: 0.6, height: 220)

                    // Right Column (52%): 3 Vertical Chinese Columns
                    HStack(alignment: .top, spacing: 14) {
                        // Solar Term or Festival Badge + Countdown + Vermilion Seal
                        VStack(spacing: 8) {
                            VerticalChineseText(
                                model.badgeTitle,
                                font: SiShiTheme.songFont(size: 14, weight: .regular),
                                color: model.festival != nil ? SiShiTheme.vermilionSeal : SiShiTheme.inkPrimary,
                                lineSpacing: 0.5
                            )
                            .padding(.vertical, 5)
                            .padding(.horizontal, 4.5)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5.5, style: .continuous)
                                    .strokeBorder(
                                        (model.festival != nil ? SiShiTheme.vermilionSeal : SiShiTheme.inkMuted).opacity(0.65),
                                        lineWidth: 0.8
                                    )
                            )

                            Circle()
                                .fill(SiShiTheme.inkMuted)
                                .frame(width: 2.5, height: 2.5)

                            VerticalChineseText(
                                model.solarTermCountdown,
                                font: SiShiTheme.songFont(size: 13, weight: .regular),
                                color: SiShiTheme.inkSecondary,
                                lineSpacing: 1
                            )

                            SeasonSealView(season: model.season, size: 19)
                                .padding(.top, 3)
                        }

                        // Four Pillars (compact vertical lineSpacing so 12 chars fit cleanly inside 220pt)
                        VerticalChineseText(
                            model.fourPillarsCompact,
                            font: SiShiTheme.songFont(size: 13, weight: .regular),
                            color: SiShiTheme.inkSecondary,
                            lineSpacing: 0.5
                        )
                        .padding(.top, 2)

                        // Lunar Date
                        VerticalChineseText(
                            model.lunarDateString,
                            font: SiShiTheme.songFont(size: 24, weight: .regular),
                            color: SiShiTheme.inkPrimary,
                            lineSpacing: 2.5
                        )
                        .padding(.top, 1)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.leading, 6)
                }
                .padding(.vertical, 26)
                .padding(.horizontal, 22)

                Rectangle()
                    .fill(SiShiTheme.hairline)
                    .frame(height: 0.6)
                    .padding(.horizontal, 28)

                // 3. Poem and landscape share one continuous lower panel.
                // Keep the date block unchanged; compact screens can reduce spacing.
                ViewThatFits(in: .vertical) {
                    poeticSection(model: model, fontSize: 22, spacing: 8, top: 43)
                    poeticSection(model: model, fontSize: 19, spacing: 5, top: 22)
                    poeticSection(model: model, fontSize: 17, spacing: 3, top: 12)
                }
                .padding(.horizontal, 26)

                Spacer(minLength: 8)

                // 4. Bottom Whisper Hint & Expandable Capsule Menu
                ZStack {
                    if showSwipeHint {
                        Text("— 左右滑动 翻阅四时 —")
                            .font(SiShiTheme.songFont(size: 11, weight: .regular))
                            .tracking(1.5)
                            .foregroundStyle(SiShiTheme.inkMuted.opacity(0.85))
                            .allowsHitTesting(false)
                            .transition(.opacity)
                    }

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

                                Button("天候") {
                                    withAnimation(.easeInOut(duration: 0.22)) {
                                        showCapsuleMenu = false
                                    }
                                    NotificationCenter.default.post(name: Notification.Name("sishi.openWeather"), object: nil)
                                }
                                .font(SiShiTheme.songFont(size: 13, weight: .regular))
                                .foregroundStyle(SiShiTheme.inkPrimary)
                                .padding(.leading, model.isToday ? 12 : 4)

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
                .padding(.bottom, 8)
            }
        }
        .task(id: model.isToday) {
            guard model.isToday, !hasSeenSwipeHint else { return }
            showSwipeHint = true
            hasSeenSwipeHint = true
            do {
                try await Task.sleep(for: .seconds(4))
            } catch {
                showSwipeHint = false
                return
            }
            withAnimation(.easeOut(duration: 0.3)) {
                showSwipeHint = false
            }
        }
    }
}
