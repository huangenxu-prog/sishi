import Foundation

// Public builds contain no credential. A personal unsigned IPA can be given
// SiShiPersonalWeather.plist in each bundle BEFORE final signing.
enum BundledWeatherCredential {
    private static let configuration: [String: String] = {
        guard let url = Bundle.main.url(forResource: "SiShiPersonalWeather", withExtension: "plist"),
              let data = try? Data(contentsOf: url),
              let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let values = plist as? [String: String] else { return [:] }
        return values
    }()
    static let apiKey = configuration["APIKey"]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    static let defaultCity = configuration["DefaultCity"]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
}
