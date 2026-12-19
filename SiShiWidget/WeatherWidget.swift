import SwiftUI
import WidgetKit
import AppIntents
import CoreLocation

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
    let entry: WeatherWidgetEntry
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                WeatherArtwork(condition: entry.snapshot?.current.condition, compact: true)
                    .frame(width: geometry.size.width, height: 52).clipped().opacity(0.85)
                WeatherWidgetPanel(entry: entry)
                    .padding(14)
                    .unredacted()
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
            .clipped()
        }
        .foregroundStyle(SiShiTheme.inkPrimary)
        .widgetURL(URL(string: "sishi://weather"))
    }
}

private struct WeatherWidgetPanel: View {
    let entry: WeatherWidgetEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let s = entry.snapshot {
                HStack(spacing: 3) {
                    Text(s.place.name + " · 天候").font(SiShiTheme.songFont(size: 11.5)).tracking(0.5)
                        .lineLimit(1).minimumScaleFactor(0.7)
                    Spacer(minLength: 0)
                }
                Spacer(minLength: 1)
                HStack(alignment: .center, spacing: 3) {
                    Text(WeatherFormat.degrees(s.current.temperature.value))
                        .font(SiShiTheme.serifFont(size: 56)).lineLimit(1).minimumScaleFactor(0.52)
                        .layoutPriority(1)
                    Spacer(minLength: 1)
                    VStack(spacing: 4) {
                        Image(systemName: s.current.condition.symbol).font(.system(size: 21, weight: .light))
                        Text(s.current.condition.text).font(SiShiTheme.songFont(size: 12))
                            .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                    }.foregroundStyle(SiShiTheme.inkSecondary)
                }
                if let day = s.daily.days.first {
                    Text("最高 \(WeatherFormat.degrees(day.temperatureMax.value))  最低 \(WeatherFormat.degrees(day.temperatureMin.value))")
                        .font(SiShiTheme.songFont(size: 10.5)).lineLimit(1).minimumScaleFactor(0.7)
                        .foregroundStyle(SiShiTheme.inkSecondary)
                }
                Spacer(minLength: 1)
                Text((s.isStale(at: entry.date) || entry.message == "缓存" ? "缓存 · " : "") + "和风天气 " + WeatherFormat.hour(s.current.validTime))
                    .font(SiShiTheme.songFont(size: 8)).lineLimit(1).minimumScaleFactor(0.65)
                    .foregroundStyle(SiShiTheme.inkMuted)
                ForEach(s.attributions.filter { URL(string: $0)?.scheme != "https" }, id: \.self) {
                    Text($0).font(.system(size: 7)).lineLimit(1)
                }
            } else {
                Text("天候").font(SiShiTheme.songFont(size: 15)).tracking(2)
                Spacer()
                Text(entry.message ?? "等待天气更新").font(SiShiTheme.songFont(size: 12))
                    .foregroundStyle(SiShiTheme.inkSecondary)
                Text("和风天气").font(SiShiTheme.songFont(size: 9)).foregroundStyle(SiShiTheme.inkMuted)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

struct CombinedWeatherWidgetView: View {
    let entry: WeatherWidgetEntry
    var body: some View {
        let model = ChineseCalendarEngine.model(for: entry.date, referenceNow: entry.date)
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                WeatherArtwork(condition: entry.snapshot?.current.condition, compact: false)
                    .frame(width: geometry.size.width, height: 65).clipped().opacity(0.85)
                HStack(spacing: 0) {
                    VStack(spacing: 3) {
                        Text(model.monthWeekdayString).font(SiShiTheme.songFont(size: 12.5)).tracking(1)
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Text(model.dayNumberString).font(SiShiTheme.serifFont(size: 62))
                            .lineLimit(1).minimumScaleFactor(0.7)
                        HStack(spacing: 4) {
                            Text(model.lunarDateString).font(SiShiTheme.songFont(size: 11))
                            SeasonSealView(season: model.season, size: 14)
                        }
                        Text(model.shichenKeString).font(SiShiTheme.songFont(size: 10.5))
                            .foregroundStyle(SiShiTheme.inkMuted).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 5)
                    Rectangle().fill(SiShiTheme.hairline).frame(width: 0.6, height: min(112, geometry.size.height * 0.76))
                    WeatherWidgetPanel(entry: entry).padding(.leading, 12)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }.padding(.horizontal, 12).padding(.vertical, 12)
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
// Each location request is bounded so WidgetKit always receives a timeline.
@MainActor
private final class WidgetLocationRequest: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation?, Never>?
    private var timeout: Task<Void, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    func locate() async -> CLLocation? {
        guard manager.isAuthorizedForWidgetUpdates else { return nil }
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            timeout = Task { [weak self] in
                try? await Task.sleep(for: .seconds(4))
                guard !Task.isCancelled else { return }
                self?.finish(nil)
            }
            manager.requestLocation()
        }
    }

    private func finish(_ location: CLLocation?) {
        guard let pending = continuation else { return }
        continuation = nil
        timeout?.cancel()
        timeout = nil
        manager.stopUpdatingLocation()
        pending.resume(returning: location)
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last
        Task { @MainActor in
            guard let location, location.horizontalAccuracy >= 0,
                  abs(location.timestamp.timeIntervalSinceNow) < 900 else {
                self.finish(nil)
                return
            }
            self.finish(location)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.finish(nil) }
    }
}

struct LiveWeatherProvider: TimelineProvider {
    private static let cacheKey = "weather.liveWidget.snapshot"
    private func cached(_ place: WeatherPlace?) -> WeatherSnapshot? {
        guard let place else { return nil }
        let own = UserDefaults.standard.data(forKey: Self.cacheKey).flatMap {
            try? JSONDecoder().decode(WeatherSnapshot.self, from: $0)
        }
        let matches = [WeatherStorage.cached(place), own].compactMap { $0 }.filter { $0.place.id == place.id }
        return matches.max {
            let lhs = WeatherFormat.date($0.current.validTime) ?? $0.fetchedAt
            let rhs = WeatherFormat.date($1.current.validTime) ?? $1.fetchedAt
            return lhs == rhs ? $0.fetchedAt < $1.fetchedAt : lhs < rhs
        }
    }
    func placeholder(in context: Context) -> WeatherWidgetEntry {
        .init(date: Date(), snapshot: nil, message: "等待天气更新")
    }
    func getSnapshot(in context: Context, completion: @escaping (WeatherWidgetEntry) -> Void) {
        let settings = WeatherStorage.settings()
        let saved = cached(settings.place ?? WeatherStorage.personalPlace())
        completion(.init(date: Date(), snapshot: saved, message: saved == nil ? "等待天气更新" : nil))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherWidgetEntry>) -> Void) {
        let settings = WeatherStorage.settings()
        Task {
            let started = Date()
            let shared = WeatherStorage.cached(settings.place)
            if WeatherStorage.sharedAvailable, let shared, shared.isReusable(at: started, maxAge: 900) {
                completion(makeTimeline(.init(date: started, snapshot: shared, message: nil), retry: false))
                return
            }

            var place = settings.place ?? WeatherStorage.personalPlace()
            if settings.automatic || place == nil {
                let locationRequest = await WidgetLocationRequest()
                if let location = await locationRequest.locate(), !settings.key.isEmpty {
                    let coordinate = location.coordinate
                    let query = String(format: "%.2f,%.2f", locale: Locale(identifier: "en_US_POSIX"), coordinate.longitude, coordinate.latitude)
                    if let resolved = try? await QWeatherService.shared.lookup(query, key: settings.key).first {
                        place = resolved
                        WeatherStorage.savePersonalPlace(resolved)
                    }
                }
            }
            if place == nil, !BundledWeatherCredential.defaultCity.isEmpty, !settings.key.isEmpty {
                place = try? await QWeatherService.shared.lookup(BundledWeatherCredential.defaultCity, key: settings.key).first
                if let place { WeatherStorage.savePersonalPlace(place) }
            }
            guard let place, !settings.key.isEmpty else {
                completion(makeTimeline(.init(date: Date(), snapshot: cached(place),
                    message: settings.key.isEmpty ? "打开四时配置" : "请允许定位"), retry: true))
                return
            }
            let previous = cached(place)
            do {
                let result = try await QWeatherService.shared.widgetWeather(place: place, key: settings.key, fallback: previous)
                if let previous,
                   let oldTime = WeatherFormat.date(previous.current.validTime),
                   let newTime = WeatherFormat.date(result.current.validTime), newTime < oldTime {
                    completion(makeTimeline(.init(date: Date(), snapshot: previous, message: "缓存"), retry: true))
                    return
                }
                if let data = try? JSONEncoder().encode(result) {
                    UserDefaults.standard.set(data, forKey: Self.cacheKey)
                }
                let date = Date()
                completion(makeTimeline(.init(date: date, snapshot: result, message: nil), retry: result.isStale(at: date)))
            } catch {
                completion(makeTimeline(.init(date: Date(), snapshot: previous,
                    message: previous == nil ? "天气暂不可用" : "缓存"), retry: true))
            }
        }
    }
    private func makeTimeline(_ entry: WeatherWidgetEntry, retry: Bool) -> Timeline<WeatherWidgetEntry> {
        let calendar = Calendar.current
        let interval = retry ? 900.0 : 1800.0
        let end = entry.date.addingTimeInterval(interval)
        let minute = calendar.component(.minute, from: entry.date)
        let next = calendar.date(byAdding: .minute, value: 15 - minute % 15, to: calendar.dateInterval(of: .minute, for: entry.date)?.start ?? entry.date) ?? end
        var entries = [entry]
        if next < end {
            entries.append(.init(date: next, snapshot: entry.snapshot, message: entry.message))
        }
        return Timeline(entries: entries, policy: .after(end))
    }
}

struct SiShiCombinedWeatherWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "SiShiWeatherCombined", provider: LiveWeatherProvider()) { entry in
            TianhouFamilyView(entry: entry)
                .containerBackground(for: .widget) { XuanPaperBackground() }
        }
        .configurationDisplayName("四时 · 天候")
        .description("小号独立天候，中号日历与天气合体，均支持自动定位。")
        .supportedFamilies([.systemSmall, .systemMedium])
        .contentMarginsDisabled()
    }
}

private struct TianhouFamilyView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WeatherWidgetEntry
    var body: some View {
        switch family {
        case .systemSmall:
            WeatherWidgetView(entry: entry)
        default:
            CombinedWeatherWidgetView(entry: entry)
        }
    }
}
