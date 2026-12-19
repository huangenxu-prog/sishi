import Foundation

@main
struct WeatherFreshnessRegression {
    static func main() {
        let t = WeatherFormat.date("2026-12-19T20:15:00+08:00")!
        let place = WeatherPlace(id: "hz", name: "上城", adm2: "杭州", adm1: "浙江", lat: "30.25", lon: "120.16")
        func sample(_ observation: String, fetchedAt: Date) -> WeatherSnapshot {
            let current = WeatherCurrent(metadata: nil, validTime: observation, condition: .init(text: "雪", code: "400"), temperature: .init(value: 1, unit: "C"), feelsLike: nil, humidity: nil)
            return .init(place: place, current: current, hourly: .init(metadata: nil, hours: []), daily: .init(metadata: nil, days: []), fetchedAt: fetchedAt)
        }
        let cached = sample("2026-12-19T16:00:00+08:00", fetchedAt: t)
        precondition(cached.isStale(at: t) && !cached.isReusable(at: t, maxAge: 900))
        let fresh = sample("2026-12-19T20:00:00+08:00", fetchedAt: t.addingTimeInterval(-10))
        precondition(!fresh.isStale(at: t) && fresh.isReusable(at: t, maxAge: 900))
        precondition(fresh.isStale(at: t.addingTimeInterval(3601)))
        precondition(!fresh.isReusable(at: t.addingTimeInterval(900), maxAge: 900))
        let outdatedFetch = sample("2026-12-19T20:00:00+08:00", fetchedAt: t.addingTimeInterval(-3601))
        precondition(outdatedFetch.isStale(at: t))
        print("WEATHER_FRESHNESS_OK")
    }
}
