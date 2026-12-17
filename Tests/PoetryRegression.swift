import Foundation

@main
struct PoetryRegression {
    static func main() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Shanghai")!
        var allBodies = Set<String>()
        for season in SiShiSeason.allCases {
            let poems = SeasonalPoems.poems(for: season)
            precondition(poems.count == 100, "Season count: \(season)")
            for poem in poems {
                precondition(poem.lines.count == 4)
                let lengths = poem.lines.map { $0.count - 1 }
                precondition(lengths.allSatisfy { $0 == lengths[0] } && [5, 7].contains(lengths[0]))
                precondition(allBodies.insert(poem.lines.joined()).inserted, "Duplicate poem")
            }
        }
        for year in 2020...2039 {
            let first = calendar.date(from: DateComponents(year: year, month: 1, day: 1))!
            let last = calendar.date(from: DateComponents(year: year + 1, month: 1, day: 1))!
            var date = first
            var ordinary = Set<String>()
            while date < last {
                let model = ChineseCalendarEngine.model(for: date, referenceNow: date)
                let later = calendar.date(byAdding: .hour, value: 12, to: date)!
                let second = ChineseCalendarEngine.model(for: date, referenceNow: later)
                precondition(model.poem.lines == second.poem.lines, "Unstable poem on \(date)")
                if model.festival == nil && !model.solarTermCountdown.hasPrefix("今日") {
                    precondition(ordinary.insert(model.poem.lines.joined()).inserted, "Repeat on \(date)")
                }
                date = calendar.date(byAdding: .day, value: 1, to: date)!
            }
        }
        print("PASS: 400 unique quatrains; 20 years of daily stability and non-repeating ordinary days.")
    }
}
