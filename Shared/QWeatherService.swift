import Foundation
import Security

struct WeatherPlace: Codable, Equatable, Identifiable, Sendable {
    let id: String
    let name: String
    let adm2: String?
    let adm1: String?
    let lat: String
    let lon: String
    var label: String {
        let parts = [adm2 ?? "", name].filter { !$0.isEmpty }
        return parts.count == 2 && parts[0] != parts[1] ? parts.joined(separator: " · ") : name
    }
    var coordinates: String? {
        guard let a = Double(lat), let b = Double(lon), a.isFinite, b.isFinite,
              abs(a) <= 90, abs(b) <= 180 else { return nil }
        return String(format: "%.2f/%.2f", locale: Locale(identifier: "en_US_POSIX"), a, b)
    }
}
struct WeatherAmount: Codable, Sendable { let value: Double; let unit: String }
struct WeatherCondition: Codable, Sendable {
    let text: String
    let code: String
    var symbol: String {
        let n = Int(code) ?? 999
        switch n {
        case 100: return "sun.max"
        case 150: return "moon.stars"
        case 101...103: return "cloud.sun"
        case 151...153: return "cloud.moon"
        case 104: return "cloud"
        case 200...299: return "wind"
        case 302...304: return "cloud.bolt.rain"
        case 300...399: return "cloud.rain"
        case 400...499: return "cloud.snow"
        case 500...599: return "cloud.fog"
        default: return "cloud"
        }
    }
}
struct WeatherMeta: Codable, Sendable { let attributions: [String]? }
struct WeatherCurrent: Codable, Sendable {
    let metadata: WeatherMeta?
    let validTime: String
    let condition: WeatherCondition
    let temperature: WeatherAmount
    let feelsLike: WeatherAmount?
    let humidity: Double?
}
struct WeatherHour: Codable, Sendable {
    let forecastTime: String
    let condition: WeatherCondition
    let temperature: WeatherAmount
}
struct WeatherHours: Codable, Sendable { let metadata: WeatherMeta?; let hours: [WeatherHour] }
struct WeatherDay: Codable, Sendable {
    struct Period: Codable, Sendable { let condition: WeatherCondition? }
    struct Astro: Codable, Sendable { let sunrise: String?; let sunset: String? }
    let forecastStartTime: String
    let temperatureMax: WeatherAmount
    let temperatureMin: WeatherAmount
    let daytime: Period?
    let astro: Astro?
}
struct WeatherDays: Codable, Sendable { let metadata: WeatherMeta?; let days: [WeatherDay] }
struct WeatherSnapshot: Codable, Sendable {
    let place: WeatherPlace
    let current: WeatherCurrent
    let hourly: WeatherHours
    let daily: WeatherDays
    let fetchedAt: Date
    var attributions: [String] {
        Array(Set([current.metadata, hourly.metadata, daily.metadata].compactMap { $0 }.flatMap { $0.attributions ?? [] })).sorted()
    }
    var stale: Bool { Date().timeIntervalSince(fetchedAt) > 3600 }
}
struct WeatherSettings: Codable, Sendable {
    var key = ""
    var place: WeatherPlace?
    var automatic = true
}
// A dedicated access group authorized by the personal signing team's
// provisioning profile. Both targets must actually retain the entitlement.
enum WeatherKeychain {
    static let accessGroup = "2V688SXB74.com.sishi.weather"
    private static var query: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.sishi.calendar.weather.settings.v1",
            kSecAttrAccount as String: "weather-configuration",
            kSecAttrAccessGroup as String: accessGroup,
            kSecAttrSynchronizable as String: false
        ]
    }

    static func read() -> (status: OSStatus, data: Data?) {
        var request = query
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var value: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &value)
        return (status, status == errSecSuccess ? value as? Data : nil)
    }

    @discardableResult
    static func write(_ data: Data) -> OSStatus {
        let changes = [kSecValueData as String: data]
        let status = SecItemUpdate(query as CFDictionary, changes as CFDictionary)
        if status != errSecItemNotFound { return status }
        var item = query
        item[kSecValueData as String] = data
        item[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let added = SecItemAdd(item as CFDictionary, nil)
        if added == errSecDuplicateItem {
            return SecItemUpdate(query as CFDictionary, changes as CFDictionary)
        }
        return added
    }
}

enum WeatherStorage {
    static let group = "group.com.sishi.calendar"
    static var sharedContainer: URL? { FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group) }
    static var sharedAvailable: Bool { sharedContainer != nil }
    static var configurationShared: Bool {
        if sharedAvailable { return true }
        let result = WeatherKeychain.read()
        return result.status == errSecSuccess && result.data.flatMap {
            try? JSONDecoder().decode(WeatherSettings.self, from: $0)
        }?.place != nil
    }
    static var sharingStatus: String {
        if sharedAvailable { return "共享容器可用" }
        let result = WeatherKeychain.read()
        switch result.status {
        case errSecSuccess: return "钥匙串配置可读取"
        case errSecItemNotFound: return "钥匙串尚未同步"
        case errSecMissingEntitlement: return "签名缺少钥匙串共享权限（-34018）"
        default: return "钥匙串状态：\(result.status)"
        }
    }
    private static func readShared(_ name: String) -> Data? {
        guard let url = sharedContainer?.appendingPathComponent(name) else { return nil }
        return try? Data(contentsOf: url)
    }
    private static func writeShared(_ data: Data, _ name: String) {
        guard let url = sharedContainer?.appendingPathComponent(name) else { return }
        try? data.write(to: url, options: .atomic)
    }
    static var defaults: UserDefaults {
        if sharedAvailable, let d = UserDefaults(suiteName: group) { return d }
        return .standard
    }
    static func settings() -> WeatherSettings {
        var value = WeatherSettings()
        if let data = readShared("weather-settings.json") ?? WeatherKeychain.read().data ?? defaults.data(forKey: "weather.settings") ?? UserDefaults.standard.data(forKey: "weather.settings"),
           let saved = try? JSONDecoder().decode(WeatherSettings.self, from: data) {
            value = saved
        }
        if !BundledWeatherCredential.apiKey.isEmpty {
            value.key = BundledWeatherCredential.apiKey
        }
        return value
    }
    static func save(_ value: WeatherSettings) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: "weather.settings")
            UserDefaults.standard.set(data, forKey: "weather.settings")
            writeShared(data, "weather-settings.json")
            WeatherKeychain.write(data)
        }
    }
    static func cached(_ place: WeatherPlace?) -> WeatherSnapshot? {
        guard let place, let data = readShared("weather-last.json").flatMap({ raw in
                  (try? JSONDecoder().decode(WeatherSnapshot.self, from: raw))?.place.id == place.id ? raw : nil
              }) ?? defaults.data(forKey: "weather.cache."+place.id),
              let value = try? JSONDecoder().decode(WeatherSnapshot.self, from: data),
              value.place.id == place.id else { return nil }
        return value
    }
    static func save(_ value: WeatherSnapshot) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: "weather.cache."+value.place.id)
            if settings().place?.id == value.place.id { writeShared(data, "weather-last.json") }
        }
    }
}
enum WeatherFailure: LocalizedError {
    case missingKey, missingPlace, invalidResponse, service(Int), geo(String), empty
    var errorDescription: String? {
        switch self {
        case .missingKey: return "请先填写和风天气 API Key"
        case .missingPlace: return "请先定位或选择城市"
        case .invalidResponse: return "天气服务返回了无法识别的数据"
        case .service(let code):
            switch code {
            case 401, 403: return "天气凭据或 API 权限无效（\(code)）"
            case 429: return "请求过于频繁，请稍后刷新"
            default: return "天气服务暂不可用（\(code)）"
            }
        case .geo(let code): return "城市查询未成功（\(code)）"
        case .empty: return "暂时没有可用的预报"
        }
    }
}
actor QWeatherService {
    static let shared = QWeatherService()
    static let host = "nf5ctyceq6.re.qweatherapi.com"
    private var inFlight: [String: Task<WeatherSnapshot, Error>] = [:]

    private func request<T: Decodable>(_ path: String, query: [URLQueryItem], key: String) async throws -> T {
        guard !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { throw WeatherFailure.missingKey }
        var url = URLComponents()
        url.scheme = "https"; url.host = Self.host; url.path = path; url.queryItems = query
        guard let endpoint = url.url else { throw WeatherFailure.invalidResponse }
        var request = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 15)
        request.setValue(key.trimmingCharacters(in: .whitespacesAndNewlines), forHTTPHeaderField: "X-QW-Api-Key")
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw WeatherFailure.invalidResponse }
        guard (200..<300).contains(http.statusCode) else { throw WeatherFailure.service(http.statusCode) }
        do { return try JSONDecoder().decode(T.self, from: data) }
        catch { throw WeatherFailure.invalidResponse }
    }

    func lookup(_ query: String, key: String) async throws -> [WeatherPlace] {
        struct Geo: Decodable { let code: String; let location: [WeatherPlace]? }
        let value: Geo = try await request("/geo/v2/city/lookup",
            query: [.init(name: "location", value: query), .init(name: "number", value: "10"), .init(name: "lang", value: "zh")], key: key)
        if value.code == "404" { return [] }
        guard value.code == "200" else { throw WeatherFailure.geo(value.code) }
        return value.location ?? []
    }

    func weather(place: WeatherPlace, key: String, force: Bool = false) async throws -> WeatherSnapshot {
        if !force, let saved = WeatherStorage.cached(place), Date().timeIntervalSince(saved.fetchedAt) < 1800 { return saved }
        guard let coordinates = place.coordinates else { throw WeatherFailure.missingPlace }
        let id = place.id
        if let task = inFlight[id] { return try await task.value }
        let task = Task<WeatherSnapshot, Error> {
            let query = [URLQueryItem(name: "lang", value: "zh"), URLQueryItem(name: "localTime", value: "true")]
            async let now: WeatherCurrent = request("/weather/v1/current/"+coordinates, query: query, key: key)
            async let hours: WeatherHours = request("/weather/v1/hourly/"+coordinates, query: query + [.init(name:"hours",value:"24")], key: key)
            async let days: WeatherDays = request("/weather/v1/daily/"+coordinates, query: query + [.init(name:"days",value:"7")], key: key)
            let result = try await WeatherSnapshot(place: place, current: now, hourly: hours, daily: days, fetchedAt: Date())
            guard !result.hourly.hours.isEmpty, !result.daily.days.isEmpty else { throw WeatherFailure.empty }
            WeatherStorage.save(result)
            return result
        }
        inFlight[id] = task
        defer { inFlight[id] = nil }
        return try await task.value
    }
}

enum WeatherFormat {
    static func degrees(_ value: Double) -> String { String(format: "%.0f°", value) }
    static func hour(_ raw: String) -> String {
        let part = raw.split(separator: "T").last.map(String.init) ?? raw
        return String(part.prefix(5))
    }
    static func day(_ raw: String) -> String { String(raw.prefix(10).suffix(5)).replacingOccurrences(of: "-", with: "/") }
    static func date(_ raw: String) -> Date? { ISO8601DateFormatter().date(from: raw) }
}
