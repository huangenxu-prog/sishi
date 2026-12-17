import SwiftUI
import WidgetKit
import AppIntents

struct WeatherWidgetIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "天候设置"
    static var description = IntentDescription("默认跟随四时天候。若签名不支持共享，可单独配置。")
    @Parameter(title: "独立城市（可留空）") var city: String?
    @Parameter(title: "独立 API Key（可留空）") var apiKey: String?
}

struct WeatherWidgetEntry: TimelineEntry {
    let date: Date
    let snapshot: WeatherSnapshot?
    let message: String?
}
struct WeatherWidgetProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> WeatherWidgetEntry { .init(date: Date(), snapshot: nil, message: "等待天气更新") }
    func snapshot(for configuration: WeatherWidgetIntent, in context: Context) async -> WeatherWidgetEntry {
        let settings = WeatherStorage.settings()
        let manual = configuration.city?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let cached = manual.isEmpty ? WeatherStorage.cached(settings.place) : nil
        // Widget snapshots should not wait for network requests. The timeline
        // performs the real refresh and always supplies a usable entry.
        return .init(date: Date(), snapshot: cached, message: cached == nil ? "打开四时配置" : nil)
    }
    func timeline(for configuration: WeatherWidgetIntent, in context: Context) async -> Timeline<WeatherWidgetEntry> {
        let settings = WeatherStorage.settings()
        let overrideKey = configuration.apiKey?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let key = !BundledWeatherCredential.apiKey.isEmpty ? BundledWeatherCredential.apiKey : (overrideKey.isEmpty ? settings.key : overrideKey)
        let city = configuration.city?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        var place = settings.place
        var message: String?
        var result: WeatherSnapshot?
        // Always finish with an explicit entry, even when configuration or network is unavailable.
        do {
            guard !key.isEmpty else { throw WeatherFailure.missingKey }
            if !city.isEmpty {
                // Never fall back to a different city if manual lookup fails.
                place = nil
                let storageKey = "weather.widget.place."+city
                if let data = WeatherStorage.defaults.data(forKey: storageKey),
                   let saved = try? JSONDecoder().decode(WeatherPlace.self, from: data) {
                    place = saved
                } else {
                    place = try await QWeatherService.shared.lookup(city, key: key).first
                    if let place, let data = try? JSONEncoder().encode(place) { WeatherStorage.defaults.set(data, forKey: storageKey) }
                }
            }
            guard let place else { throw WeatherFailure.missingPlace }
            result = try await QWeatherService.shared.weather(place: place, key: key)
        } catch {
            // A resolved manual city may have a district-qualified display name.
            // The cache itself is validated against the resolved place ID.
            result = WeatherStorage.cached(place)
            if result != nil {
                message = "缓存"
            } else if key.isEmpty || place == nil {
                message = "长按设置天候"
            } else {
                message = "天气暂不可用"
            }
        }
        let now = Date()
        return Timeline(entries: [.init(date: now, snapshot: result, message: message)], policy: .after(now.addingTimeInterval(result == nil ? 900 : 3600)))
    }
}
struct WeatherWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WeatherWidgetEntry
    var body: some View {
        GeometryReader { geometry in
        ZStack(alignment: .bottom) {
            WeatherArtwork(condition: entry.snapshot?.current.condition, compact: true)
                .frame(width: geometry.size.width, height: family == .systemSmall ? 50 : 78)
                .clipped().opacity(0.85)
            if let s = entry.snapshot {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(s.place.name).font(SiShiTheme.songFont(size: 13)).lineLimit(1)
                        HStack(spacing: 7) {
                            Text(WeatherFormat.degrees(s.current.temperature.value)).font(SiShiTheme.serifFont(size: 42)).minimumScaleFactor(0.6).lineLimit(1)
                            Image(systemName: s.current.condition.symbol).font(.system(size: 18, weight: .light))
                        }
                        Text(s.current.condition.text).font(SiShiTheme.songFont(size: 12)).lineLimit(1)
                        if let day = s.daily.days.first {
                            Text("最高 \(WeatherFormat.degrees(day.temperatureMax.value))  最低 \(WeatherFormat.degrees(day.temperatureMin.value))").font(SiShiTheme.songFont(size: 10)).lineLimit(1).minimumScaleFactor(0.75)
                        }
                        Spacer(minLength: 0)
                        Text((s.stale || entry.message != nil ? "缓存 · " : "") + "和风天气 " + WeatherFormat.hour(s.current.validTime))
                            .font(.system(size: 8)).foregroundStyle(SiShiTheme.inkSecondary).lineLimit(1).minimumScaleFactor(0.75)
                        ForEach(s.attributions.filter { URL(string: $0)?.scheme != "https" }, id: \.self) {
                            Text($0).font(.system(size: 7)).foregroundStyle(SiShiTheme.inkSecondary).lineLimit(1)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if family == .systemMedium {
                        Rectangle().fill(SiShiTheme.hairline).frame(width: 0.6, height: 92)
                        HStack(spacing: 8) {
                            ForEach(Array(s.hourly.hours.prefix(4).enumerated()), id: \.offset) { item in
                                VStack(spacing: 8) {
                                    Text(WeatherFormat.hour(item.element.forecastTime)).font(SiShiTheme.serifFont(size: 10))
                                    Image(systemName: item.element.condition.symbol).font(.system(size: 16, weight: .light))
                                    Text(WeatherFormat.degrees(item.element.temperature.value)).font(SiShiTheme.serifFont(size: 15))
                                }
                            }
                        }.frame(maxWidth: .infinity)
                    }
                }.padding(12)
            } else {
                VStack(alignment: .leading, spacing: 7) {
                    Text("天候").font(SiShiTheme.songFont(size: 18)).tracking(3)
                    Spacer()
                    Text(entry.message ?? "打开四时配置").font(SiShiTheme.songFont(size: 13))
                    Text("和风天气").font(.system(size: 10)).foregroundStyle(SiShiTheme.inkMuted)
                }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
                    .unredacted()
            }
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
        .clipped()
        }
        .foregroundStyle(SiShiTheme.inkPrimary)
        .widgetURL(URL(string: "sishi://weather"))
    }
}
struct SiShiWeatherWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "SiShiWeather", intent: WeatherWidgetIntent.self, provider: WeatherWidgetProvider()) { entry in
            WeatherWidgetView(entry: entry).containerBackground(for: .widget) { XuanPaperBackground() }
        }
        .configurationDisplayName("天候 · 独立设置")
        .description("知冷暖，观天候。与四时日历相配的宋式天气小组件。")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}


// The default weather widget uses the same non-AppIntent lifecycle as the
// calendar widget. The original configurable widget remains a fallback.
struct LiveWeatherProvider: TimelineProvider {
    private func cachedEntry() -> WeatherWidgetEntry {
        let settings = WeatherStorage.settings()
        let place = settings.place ?? WeatherStorage.personalPlace()
        let cached = WeatherStorage.cached(place)
        let message: String? = cached != nil ? nil : (!BundledWeatherCredential.defaultCity.isEmpty
            ? "等待天气更新" : "打开四时同步")
        return .init(date: Date(), snapshot: cached, message: message)
    }
    func placeholder(in context: Context) -> WeatherWidgetEntry {
        .init(date: Date(), snapshot: nil, message: "等待天气更新")
    }
    func getSnapshot(in context: Context, completion: @escaping (WeatherWidgetEntry) -> Void) {
        completion(cachedEntry())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherWidgetEntry>) -> Void) {
        let entry = cachedEntry()
        let settings = WeatherStorage.settings()
        if let saved = entry.snapshot, Date().timeIntervalSince(saved.fetchedAt) < 1800 {
            completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(1800))))
            return
        }
        guard !settings.key.isEmpty else {
            completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(900))))
            return
        }
        Task {
            var place = settings.place ?? WeatherStorage.personalPlace()
            do {
                if place == nil, !BundledWeatherCredential.defaultCity.isEmpty {
                    place = try await QWeatherService.shared.lookup(BundledWeatherCredential.defaultCity, key: settings.key).first
                    if let place { WeatherStorage.savePersonalPlace(place) }
                }
                guard let place else { throw WeatherFailure.missingPlace }
                let result = try await QWeatherService.shared.weather(place: place, key: settings.key)
                let now = Date()
                completion(Timeline(entries: [.init(date: now, snapshot: result, message: nil)],
                                    policy: .after(now.addingTimeInterval(3600))))
            } catch {
                let now = Date()
                let cached = WeatherStorage.cached(place)
                completion(Timeline(entries: [.init(date: now, snapshot: cached,
                                                    message: cached == nil ? "天气暂不可用" : "缓存")],
                                    policy: .after(now.addingTimeInterval(900))))
            }
        }
    }
}
struct SiShiLiveWeatherWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SiShiWeatherLive", provider: LiveWeatherProvider()) { entry in
            WeatherWidgetView(entry: entry).containerBackground(for: .widget) { XuanPaperBackground() }
        }
        .configurationDisplayName("四时 · 天候")
        .description("自动跟随四时天气页面的城市与数据。")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}
