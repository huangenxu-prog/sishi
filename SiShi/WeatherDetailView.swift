import SwiftUI
import CoreLocation
import WidgetKit

@MainActor
final class WeatherViewModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var settings = WeatherStorage.settings()
    @Published var snapshot: WeatherSnapshot?
    @Published var error: String?
    @Published var busy = false
    @Published var matches: [WeatherPlace] = []
    @Published var searching = false
    private let location = CLLocationManager()
    private var pendingLocation = false
    private var lastLocation: Date?
    private var requestID = UUID()

    override init() {
        super.init()
        location.delegate = self
        location.desiredAccuracy = kCLLocationAccuracyKilometer
        snapshot = WeatherStorage.cached(settings.place)
    }
    private func reloadWeatherWidgets() {
        WidgetCenter.shared.reloadTimelines(ofKind: "SiShiWeatherLive")
        WidgetCenter.shared.reloadTimelines(ofKind: "SiShiWeatherCombined")
        WidgetCenter.shared.reloadTimelines(ofKind: "SiShiWeather")
    }
    func configure(key: String) {
        settings.key = BundledWeatherCredential.apiKey.isEmpty
            ? key.trimmingCharacters(in: .whitespacesAndNewlines)
            : BundledWeatherCredential.apiKey
        WeatherStorage.save(settings)
        reloadWeatherWidgets()
    }
    func start() async {
        guard !settings.key.isEmpty else { return }
        WeatherStorage.save(settings)
        if let cached = snapshot { WeatherStorage.save(cached) }
        reloadWeatherWidgets()
        if settings.automatic { locate() }
        if settings.place != nil { await refresh() }
    }
    func refresh(force: Bool = false) async {
        guard let place = settings.place else { error = WeatherFailure.missingPlace.localizedDescription; return }
        guard !settings.key.isEmpty else { error = WeatherFailure.missingKey.localizedDescription; return }
        let id = UUID(); requestID = id
        let key = settings.key
        busy = true; error = nil
        if snapshot?.place.id != place.id { snapshot = WeatherStorage.cached(place) }
        defer { if requestID == id { busy = false } }
        do {
            let result = try await QWeatherService.shared.weather(place: place, key: key, force: force)
            guard requestID == id else { return }
            snapshot = result
            reloadWeatherWidgets()
        } catch {
            guard requestID == id else { return }
            self.error = error.localizedDescription
        }
    }
    func search(_ query: String) async {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { matches = []; return }
        searching = true
        defer { searching = false }
        do { matches = try await QWeatherService.shared.lookup(term, key: settings.key); error = matches.isEmpty ? "没有找到该城市" : nil }
        catch { self.error = error.localizedDescription }
    }
    func choose(_ place: WeatherPlace, automatic: Bool = false) {
        settings.place = place; settings.automatic = automatic
        WeatherStorage.save(settings)
        snapshot = WeatherStorage.cached(place)
        matches = []
        if !automatic { pendingLocation = false; location.stopUpdatingLocation() }
        Task { await refresh() }
    }
    func locate(force: Bool = false) {
        guard !settings.key.isEmpty else { error = WeatherFailure.missingKey.localizedDescription; return }
        if !force, let lastLocation, Date().timeIntervalSince(lastLocation) < 1800 { return }
        settings.automatic = true; WeatherStorage.save(settings)
        pendingLocation = true
        switch location.authorizationStatus {
        case .notDetermined: location.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: location.requestLocation()
        default: pendingLocation = false; error = "定位未授权，请手动选择城市"
        }
    }
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            guard pendingLocation else { return }
            switch location.authorizationStatus {
            case .authorizedAlways, .authorizedWhenInUse: location.requestLocation()
            case .denied, .restricted: pendingLocation = false; error = "定位未授权，请手动选择城市"
            default: break
            }
        }
    }
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let point = locations.last?.coordinate else { return }
        let query = String(format: "%.2f,%.2f", locale: Locale(identifier: "en_US_POSIX"), point.longitude, point.latitude)
        Task { @MainActor in
            guard pendingLocation else { return }
            pendingLocation = false
            do {
                guard let place = try await QWeatherService.shared.lookup(query, key: settings.key).first else { throw WeatherFailure.missingPlace }
                guard settings.automatic else { return }
                lastLocation = Date()
                choose(place, automatic: true)
            } catch { self.error = error.localizedDescription }
        }
    }
    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError failure: Error) {
        Task { @MainActor in
            guard pendingLocation else { return }
            pendingLocation = false; error = "定位失败，请手动选择城市"
        }
    }
}

struct WeatherDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var model = WeatherViewModel()
    @State private var showSettings = false
    @State private var draftKey = ""
    @State private var query = ""
    @State private var attemptedStart = false

    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let inset: CGFloat = width < 350 ? 18 : 24
            let contentWidth = max(0, width - inset * 2)
            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        if let snapshot = model.snapshot {
                            current(snapshot)
                            rule
                            hourly(snapshot)
                            rule
                            daily(snapshot)
                            if let error = model.error { status(error) }
                            footer(snapshot)
                        } else {
                            VStack(spacing: 20) {
                                Text("知冷暖 · 观天候").font(SiShiTheme.songFont(size: 20)).tracking(3)
                                if model.busy { ProgressView() }
                                Text(model.error ?? (model.settings.key.isEmpty ? "首次使用，请配置天气服务。" : "定位或选择城市后，即可查看天气。"))
                                    .font(SiShiTheme.songFont(size: 14)).multilineTextAlignment(.center)
                                Button("配置天候") { openSettings() }.buttonStyle(.bordered).tint(SiShiTheme.inkSecondary)
                            }.padding(.top, 75)
                        }
                    }
                    .frame(width: contentWidth)
                    .padding(.horizontal, inset)
                    .padding(.top, 10)
                    .padding(.bottom, 16)
                    .foregroundStyle(SiShiTheme.inkPrimary)
                    .frame(width: width)
                }
                .frame(width: width)
                .refreshable { await model.refresh(force: true) }
            }
            .frame(width: width, height: geometry.size.height)
            .background {
                // Only the decorative background extends under the home indicator.
                // Its intrinsic image width cannot participate in foreground layout.
                GeometryReader { canvas in
                    ZStack(alignment: .bottom) {
                        XuanPaperBackground()
                        WeatherArtwork(condition: model.snapshot?.current.condition, compact: false)
                            .frame(width: canvas.size.width,
                                   height: min(canvas.size.height * 0.46, 420))
                            .clipped()
                            .opacity(0.72)
                    }
                    .frame(width: canvas.size.width, height: canvas.size.height)
                    .clipped()
                }
                .ignoresSafeArea(edges: .bottom)
                .allowsHitTesting(false)
            }
        }
        .background { SiShiTheme.paperBase.ignoresSafeArea() }
        .task {
            guard !attemptedStart else { return }
            attemptedStart = true
            if model.settings.key.isEmpty { openSettings() } else { await model.start() }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active && !showSettings && !model.settings.key.isEmpty { Task { await model.start() } }
        }
        .sheet(isPresented: $showSettings) { configuration }
    }
    private var header: some View {
        HStack {
            Button { dismiss() } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
            Spacer()
            Text("天候").font(SiShiTheme.songFont(size: 20)).tracking(5)
            Spacer()
            Button { openSettings() } label: { Image(systemName: "ellipsis").frame(width: 44, height: 44) }
        }.foregroundStyle(SiShiTheme.inkPrimary).padding(.horizontal, 15)
    }
    private var rule: some View { Rectangle().fill(SiShiTheme.hairline).frame(height: 0.6) }
    private func current(_ s: WeatherSnapshot) -> some View {
        VStack(spacing: 7) {
            Button { openSettings() } label: {
                HStack(spacing: 5) {
                    Text(s.place.label).font(SiShiTheme.songFont(size: 17)).tracking(2)
                    Image(systemName: "chevron.down").font(.system(size: 10))
                }
            }.buttonStyle(.plain)
            HStack(spacing: 14) {
                Text(WeatherFormat.degrees(s.current.temperature.value)).font(SiShiTheme.serifFont(size: 90)).minimumScaleFactor(0.6).lineLimit(1)
                Image(systemName: s.current.condition.symbol).font(.system(size: 29, weight: .light)).foregroundStyle(SiShiTheme.inkSecondary)
                SeasonSealView(season: ChineseCalendarEngine.model(for: Date()).season, size: 22)
            }
            Text(s.current.condition.text).font(SiShiTheme.songFont(size: 19)).tracking(3)
            if let day = s.daily.days.first {
                Text("最高 \(WeatherFormat.degrees(day.temperatureMax.value))    最低 \(WeatherFormat.degrees(day.temperatureMin.value))")
                    .font(SiShiTheme.songFont(size: 13)).foregroundStyle(SiShiTheme.inkSecondary)
            }
            HStack(spacing: 18) {
                if let f = s.current.feelsLike { Text("体感 \(WeatherFormat.degrees(f.value))") }
                if let h = s.current.humidity { Text("湿度 \(Int((h * 100).rounded()))%") }
            }.font(SiShiTheme.songFont(size: 12)).foregroundStyle(SiShiTheme.inkMuted)
        }.frame(maxWidth: .infinity)
    }
    private func hourly(_ s: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日天候 · 逐时").font(SiShiTheme.songFont(size: 15)).tracking(2)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(Array(s.hourly.hours.prefix(24).enumerated()), id: \.offset) { item in
                        VStack(spacing: 9) {
                            Text(WeatherFormat.hour(item.element.forecastTime)).font(SiShiTheme.serifFont(size: 12)).foregroundStyle(SiShiTheme.inkMuted)
                            Image(systemName: item.element.condition.symbol).font(.system(size: 19, weight: .light)).foregroundStyle(SiShiTheme.inkSecondary)
                            Text(WeatherFormat.degrees(item.element.temperature.value)).font(SiShiTheme.serifFont(size: 19))
                        }.frame(width: 45)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .clipped()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    private func daily(_ s: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("七日晴雨").font(SiShiTheme.songFont(size: 15)).tracking(2)
            ForEach(Array(s.daily.days.prefix(7).enumerated()), id: \.offset) { item in
                let day = item.element
                HStack(spacing: 9) {
                    Text(item.offset == 0 ? "今日" : WeatherFormat.day(day.forecastStartTime))
                        .font(SiShiTheme.songFont(size: 13)).frame(width: 44, alignment: .leading)
                    Image(systemName: day.daytime?.condition?.symbol ?? "cloud").font(.system(size: 15, weight: .light)).frame(width: 23)
                    Text(day.daytime?.condition?.text ?? "—").font(SiShiTheme.songFont(size: 12)).lineLimit(1)
                    Spacer(minLength: 2)
                    Text(WeatherFormat.degrees(day.temperatureMin.value)).foregroundStyle(SiShiTheme.inkMuted)
                        .frame(width: 34, alignment: .trailing)
                    Capsule().fill(SiShiTheme.hairline).frame(width: 30, height: 3)
                    Text(WeatherFormat.degrees(day.temperatureMax.value))
                        .frame(width: 34, alignment: .trailing)
                }.font(SiShiTheme.serifFont(size: 14))
            }
        }
    }
    private func footer(_ s: WeatherSnapshot) -> some View {
        VStack(spacing: 4) {
            Text((s.stale ? "缓存 · " : "") + "观测 " + WeatherFormat.hour(s.current.validTime) + "  ·  和风天气")
                .font(SiShiTheme.songFont(size: 11)).foregroundStyle(SiShiTheme.inkSecondary)
            ForEach(s.attributions, id: \.self) { value in
                if let url = URL(string: value), url.scheme == "https" {
                    Link(url.host?.hasSuffix("qweather.com") == true ? "数据来源说明" : (url.host ?? "数据来源"), destination: url)
                        .font(SiShiTheme.songFont(size: 11))
                        .foregroundStyle(SiShiTheme.inkSecondary)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                        .multilineTextAlignment(.center)
                } else { Text(value).font(.system(size: 10)).foregroundStyle(SiShiTheme.inkSecondary) }
            }
        }.frame(maxWidth: .infinity)
    }
    private func status(_ message: String) -> some View {
        Text(message).font(SiShiTheme.songFont(size: 12)).foregroundStyle(SiShiTheme.vermilionSeal)
    }
    private func openSettings() { draftKey = model.settings.key; query = ""; showSettings = true }
    private var configuration: some View {
        NavigationStack {
            Form {
                if BundledWeatherCredential.apiKey.isEmpty {
                    Section("天气服务") {
                        SecureField("和风天气 API Key", text: $draftKey).textInputAutocapitalization(.never).autocorrectionDisabled()
                        Button("保存凭据") { model.configure(key: draftKey); Task { await model.start() } }
                        Text("凭据保存在本机，不写入公开源码。").font(.footnote)
                    }
                }
                Section("城市") {
                    Button { model.configure(key: draftKey); model.locate(force: true); showSettings = false } label: { Label("使用当前位置", systemImage: "location") }
                    HStack {
                        TextField("输入城市或区县", text: $query).onSubmit { model.configure(key: draftKey); Task { await model.search(query) } }
                        Button("查找") { model.configure(key: draftKey); Task { await model.search(query) } }.disabled(model.searching)
                    }
                    ForEach(model.matches) { place in
                        Button { model.choose(place); showSettings = false } label: { VStack(alignment: .leading) { Text(place.label); Text(place.adm1 ?? "").font(.caption).foregroundStyle(.secondary) } }
                    }
                    if let error = model.error { Text(error).font(.footnote).foregroundStyle(.red) }
                }
                Section("天气小组件") {
                    if !BundledWeatherCredential.defaultCity.isEmpty {
                        Text("个人安装包 · 天气小组件自动定位，定位不可用时显示上次位置或预设城市。").font(.footnote)
                        Button("刷新天气小组件") {
                            WidgetCenter.shared.reloadTimelines(ofKind: "SiShiWeatherLive")
        WidgetCenter.shared.reloadTimelines(ofKind: "SiShiWeatherCombined")
                            Task { await model.refresh(force: true) }
                        }
                    } else if WeatherStorage.sharedAvailable {
                        Text("共享容器可用 · 默认组件跟随当前城市").font(.footnote)
                        Button("同步天气小组件") {
                            WeatherStorage.save(model.settings)
                            if let cached = model.snapshot { WeatherStorage.save(cached) }
                            WidgetCenter.shared.reloadTimelines(ofKind: "SiShiWeatherLive")
        WidgetCenter.shared.reloadTimelines(ofKind: "SiShiWeatherCombined")
                            WidgetCenter.shared.reloadTimelines(ofKind: "SiShiWeather")
                            Task { await model.refresh(force: true) }
                        }
                    } else {
                        Text("当前签名未提供共享容器。默认组件无法读取 App 的天气，请添加“天候 · 独立设置”作为备用。").font(.footnote)
                    }
                }
            }.navigationTitle("天候设置").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("完成") { model.configure(key: draftKey); showSettings = false; Task { await model.start() } } } }
        }
    }
}
