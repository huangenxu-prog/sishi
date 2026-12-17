import Foundation

public enum SiShiSeason: String, CaseIterable, Sendable {
    case spring = "春"
    case summer = "夏"
    case autumn = "秋"
    case winter = "冬"

    public var assetKey: String {
        switch self {
        case .spring: return "art_season_spring"
        case .summer: return "art_season_summer"
        case .autumn: return "art_season_autumn"
        case .winter: return "art_season_winter"
        }
    }
}

public enum TraditionalFestival: String, CaseIterable, Sendable {
    case chuxi     = "除夕"
    case chunjie   = "春节"
    case yuanxiao  = "元宵"
    case qingming  = "清明"
    case duanwu    = "端午"
    case qixi      = "七夕"
    case zhongqiu  = "中秋"
    case chongyang = "重阳"
    case laba      = "腊八"

    public var assetKey: String {
        switch self {
        case .chuxi:     return "art_festival_chuxi"
        case .chunjie:   return "art_festival_chunjie"
        case .yuanxiao:  return "art_festival_yuanxiao"
        case .qingming:  return "art_festival_qingming"
        case .duanwu:    return "art_festival_duanwu"
        case .qixi:      return "art_festival_qixi"
        case .zhongqiu:  return "art_festival_zhongqiu"
        case .chongyang: return "art_festival_chongyang"
        case .laba:      return "art_festival_laba"
        }
    }
}

public struct DailyPoem: Sendable {
    public let lines: [String]
    public let attribution: String

    public init(lines: [String], attribution: String) {
        self.lines = lines
        self.attribution = attribution
    }

    public init(line1: String, line2: String, attribution: String) {
        self.init(lines: [line1, line2], attribution: attribution)
    }

    public var line1: String { lines.first ?? "" }
    public var line2: String { lines.dropFirst().first ?? "" }
}

public struct SiShiDayModel: Sendable {
    public let date: Date
    public let yearString: String          // e.g. "2026"
    public let monthWeekdayString: String  // e.g. "十二月 · 星期三"
    public let dayNumberString: String     // e.g. "16"
    public let shichenKeString: String     // e.g. "巳时五刻"
    public let lunarDateString: String     // e.g. "冬月初八"
    public let yearPillar: String          // e.g. "丙午年"
    public let monthPillar: String         // e.g. "庚子月"
    public let dayPillar: String           // e.g. "甲子日"
    public let hourPillar: String          // e.g. "己巳时"
    public let solarTermName: String       // e.g. "大雪"
    public let solarTermKey: String        // e.g. "art_term_daxue"
    public let solarTermCountdown: String  // e.g. "距冬至六天"
    public let festival: TraditionalFestival?
    public let season: SiShiSeason         // e.g. .winter ("冬")
    public let poem: DailyPoem
    public let isToday: Bool

    /// Badge text shown in the top-left of the right column (Festival overrides Solar Term on festival days)
    public var badgeTitle: String {
        festival?.rawValue ?? solarTermName
    }

    /// Ordered artwork asset lookup keys: Festival > 24 Solar Term > Season
    public var artworkAssetCandidates: [String] {
        var keys: [String] = []
        if let festival {
            keys.append(festival.assetKey)
        }
        keys.append(solarTermKey)
        keys.append(season.assetKey)
        return keys
    }

    public var fourPillarsCompact: String {
        "\(yearPillar) \(monthPillar) \(dayPillar) \(hourPillar)"
    }

    public var threePillarsCompact: String {
        "\(yearPillar) \(monthPillar) \(dayPillar)"
    }
}

public enum ChineseCalendarEngine {
    private static let stems = ["甲", "乙", "丙", "丁", "戊", "己", "庚", "辛", "壬", "癸"]
    private static let branches = ["子", "丑", "寅", "卯", "辰", "巳", "午", "未", "申", "酉", "戌", "亥"]
    private static let chineseMonths = ["", "一月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "十一月", "十二月"]
    private static let chineseWeekdays = ["", "星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六"]
    private static let lunarMonths = ["", "正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "冬月", "腊月"]
    private static let lunarDays = [
        "", "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
        "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
        "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"
    ]
    private static let keNames = ["一刻", "二刻", "三刻", "四刻", "五刻", "六刻", "七刻", "八刻"]

    private struct TermSpec {
        let name: String
        let assetKey: String
        let month: Int
        let c21: Double
        let season: SiShiSeason
        let branchIndex: Int
        let isJie: Bool
    }

    private static let termSpecs: [TermSpec] = [
        TermSpec(name: "小寒", assetKey: "art_term_xiaohan",   month: 1,  c21: 5.4055,  season: .winter, branchIndex: 1,  isJie: true),
        TermSpec(name: "大寒", assetKey: "art_term_dahan",     month: 1,  c21: 20.12,   season: .winter, branchIndex: 1,  isJie: false),
        TermSpec(name: "立春", assetKey: "art_term_lichun",    month: 2,  c21: 3.87,    season: .spring, branchIndex: 2,  isJie: true),
        TermSpec(name: "雨水", assetKey: "art_term_yushui",    month: 2,  c21: 18.73,   season: .spring, branchIndex: 2,  isJie: false),
        TermSpec(name: "惊蛰", assetKey: "art_term_jingzhe",   month: 3,  c21: 5.63,    season: .spring, branchIndex: 3,  isJie: true),
        TermSpec(name: "春分", assetKey: "art_term_chunfen",   month: 3,  c21: 20.646,  season: .spring, branchIndex: 3,  isJie: false),
        TermSpec(name: "清明", assetKey: "art_term_qingming",  month: 4,  c21: 4.81,    season: .spring, branchIndex: 4,  isJie: true),
        TermSpec(name: "谷雨", assetKey: "art_term_guyu",      month: 4,  c21: 20.1,    season: .spring, branchIndex: 4,  isJie: false),
        TermSpec(name: "立夏", assetKey: "art_term_lixia",     month: 5,  c21: 5.52,    season: .summer, branchIndex: 5,  isJie: true),
        TermSpec(name: "小满", assetKey: "art_term_xiaoman",   month: 5,  c21: 21.04,   season: .summer, branchIndex: 5,  isJie: false),
        TermSpec(name: "芒种", assetKey: "art_term_mangzhong", month: 6,  c21: 5.678,   season: .summer, branchIndex: 6,  isJie: true),
        TermSpec(name: "夏至", assetKey: "art_term_xiazhi",    month: 6,  c21: 21.37,   season: .summer, branchIndex: 6,  isJie: false),
        TermSpec(name: "小暑", assetKey: "art_term_xiaoshu",   month: 7,  c21: 7.108,   season: .summer, branchIndex: 7,  isJie: true),
        TermSpec(name: "大暑", assetKey: "art_term_dashu",     month: 7,  c21: 22.83,   season: .summer, branchIndex: 7,  isJie: false),
        TermSpec(name: "立秋", assetKey: "art_term_liqiu",     month: 8,  c21: 7.5,     season: .autumn, branchIndex: 8,  isJie: true),
        TermSpec(name: "处暑", assetKey: "art_term_chushu",    month: 8,  c21: 23.13,   season: .autumn, branchIndex: 8,  isJie: false),
        TermSpec(name: "白露", assetKey: "art_term_bailu",     month: 9,  c21: 7.646,   season: .autumn, branchIndex: 9,  isJie: true),
        TermSpec(name: "秋分", assetKey: "art_term_qiufen",    month: 9,  c21: 23.042,  season: .autumn, branchIndex: 9,  isJie: false),
        TermSpec(name: "寒露", assetKey: "art_term_hanlu",     month: 10, c21: 8.318,   season: .autumn, branchIndex: 10, isJie: true),
        TermSpec(name: "霜降", assetKey: "art_term_shuangjiang", month: 10, c21: 23.438, season: .autumn, branchIndex: 10, isJie: false),
        TermSpec(name: "立冬", assetKey: "art_term_lidong",    month: 11, c21: 7.438,   season: .winter, branchIndex: 11, isJie: true),
        TermSpec(name: "小雪", assetKey: "art_term_xiaoxue",   month: 11, c21: 22.36,   season: .winter, branchIndex: 11, isJie: false),
        TermSpec(name: "大雪", assetKey: "art_term_daxue",     month: 12, c21: 7.18,    season: .winter, branchIndex: 0,  isJie: true),
        TermSpec(name: "冬至", assetKey: "art_term_dongzhi",   month: 12, c21: 21.94,   season: .winter, branchIndex: 0,  isJie: false)
    ]

    private static func safeMod(_ value: Int, _ modulus: Int) -> Int {
        ((value % modulus) + modulus) % modulus
    }

    private static func termDay(year: Int, spec: TermSpec) -> Int {
        let y = year % 100
        let leapAdjust = (spec.month <= 2) ? ((y - 1) / 4) : (y / 4)
        return Int(Double(y) * 0.2422 + spec.c21) - leapAdjust
    }

    private static func termDates(for year: Int, calendar: Calendar) -> [(spec: TermSpec, date: Date)] {
        termSpecs.compactMap { spec in
            var comps = DateComponents()
            comps.year = year
            comps.month = spec.month
            comps.day = termDay(year: year, spec: spec)
            comps.hour = 0
            comps.minute = 0
            comps.second = 0
            guard let d = calendar.date(from: comps) else { return nil }
            return (spec, d)
        }
    }

    private static func chineseNumber(_ n: Int) -> String {
        let digits = ["零", "一", "二", "三", "四", "五", "六", "七", "八", "九"]
        if n <= 0 { return "零" }
        if n < 10 { return digits[n] }
        if n == 10 { return "十" }
        if n < 20 { return "十" + digits[n % 10] }
        let tens = digits[n / 10]
        let ones = n % 10 == 0 ? "" : digits[n % 10]
        return tens + "十" + ones
    }

    private static func detectFestival(
        date: Date,
        lMonth: Int,
        lDay: Int,
        isLeap: Bool,
        isQingmingDay: Bool,
        gregorian: Calendar,
        chinese: Calendar
    ) -> TraditionalFestival? {
        if isQingmingDay {
            return .qingming
        }
        guard !isLeap else { return nil }

        // Check 除夕 (day before 正月初一)
        if let tomorrow = gregorian.date(byAdding: .day, value: 1, to: date) {
            let tComps = chinese.dateComponents([.month, .day, .isLeapMonth], from: tomorrow)
            if (tComps.month == 1) && (tComps.day == 1) && !(tComps.isLeapMonth ?? false) {
                return .chuxi
            }
        }

        switch (lMonth, lDay) {
        case (1, 1):   return .chunjie
        case (1, 15):  return .yuanxiao
        case (5, 5):   return .duanwu
        case (7, 7):   return .qixi
        case (8, 15):  return .zhongqiu
        case (9, 9):   return .chongyang
        case (12, 8):  return .laba
        default:       return nil
        }
    }

    public static func model(for date: Date, referenceNow: Date = Date()) -> SiShiDayModel {
        let gregorian = Calendar(identifier: .gregorian)
        let chinese = Calendar(identifier: .chinese)

        let startOfDay = gregorian.startOfDay(for: date)
        let todayStart = gregorian.startOfDay(for: referenceNow)
        let isToday = (startOfDay == todayStart)

        let comps = gregorian.dateComponents([.year, .month, .day, .weekday, .hour, .minute], from: date)
        let year = comps.year ?? 2026
        let month = comps.month ?? 1
        let day = comps.day ?? 1
        let weekday = comps.weekday ?? 1

        let timeSource = isToday ? referenceNow : date
        let timeComps = gregorian.dateComponents([.hour, .minute], from: timeSource)
        let hour = timeComps.hour ?? 10
        let minute = timeComps.minute ?? 0

        let yearString = "\(year)"
        let monthName = (month >= 1 && month <= 12) ? chineseMonths[month] : "\(month)月"
        let weekdayName = (weekday >= 1 && weekday <= 7) ? chineseWeekdays[weekday] : ""
        let monthWeekdayString = "\(monthName) · \(weekdayName)"
        let dayNumberString = "\(day)"

        let lunarComps = chinese.dateComponents([.month, .day, .isLeapMonth], from: date)
        let lMonth = lunarComps.month ?? 1
        let lDay = lunarComps.day ?? 1
        let isLeap = lunarComps.isLeapMonth ?? false
        let lMonthStr = (isLeap ? "闰" : "") + ((lMonth >= 1 && lMonth <= 12) ? lunarMonths[lMonth] : "\(lMonth)月")
        let lDayStr = (lDay >= 1 && lDay <= 30) ? lunarDays[lDay] : "\(lDay)"
        let lunarDateString = "\(lMonthStr)\(lDayStr)"

        let allTerms = termDates(for: year - 1, calendar: gregorian)
            + termDates(for: year, calendar: gregorian)
            + termDates(for: year + 1, calendar: gregorian)

        var currentTerm = allTerms.first!
        var nextTerm = allTerms.last!
        for item in allTerms {
            if item.date <= startOfDay {
                currentTerm = item
            } else {
                nextTerm = item
                break
            }
        }

        let isQingmingDay = (currentTerm.spec.name == "清明" && currentTerm.date == startOfDay)
        let festival = detectFestival(
            date: startOfDay,
            lMonth: lMonth,
            lDay: lDay,
            isLeap: isLeap,
            isQingmingDay: isQingmingDay,
            gregorian: gregorian,
            chinese: chinese
        )

        let daysToNext = gregorian.dateComponents([.day], from: startOfDay, to: nextTerm.date).day ?? 1
        let solarTermName = currentTerm.spec.name
        let solarTermCountdown: String
        if let festival {
            solarTermCountdown = "今日\(festival.rawValue)"
        } else if currentTerm.date == startOfDay {
            solarTermCountdown = "今日\(currentTerm.spec.name)"
        } else {
            solarTermCountdown = "距\(nextTerm.spec.name)\(chineseNumber(daysToNext))天"
        }
        let season = currentTerm.spec.season

        // Four Pillars
        let liChunThisYear = termDates(for: year, calendar: gregorian).first(where: { $0.spec.name == "立春" })?.date ?? startOfDay
        let baziYear = (startOfDay < liChunThisYear) ? (year - 1) : year
        let yearStemIdx = safeMod(baziYear - 4, 10)
        let yearBranchIdx = safeMod(baziYear - 4, 12)
        let yearPillar = "\(stems[yearStemIdx])\(branches[yearBranchIdx])年"

        let latestJie = allTerms.last(where: { $0.spec.isJie && $0.date <= startOfDay }) ?? currentTerm
        let monthBranchIdx = latestJie.spec.branchIndex
        let yinOffset = safeMod(monthBranchIdx - 2, 12)
        let firstMonthStem = ((yearStemIdx % 5) * 2 + 2) % 10
        let monthStemIdx = (firstMonthStem + yinOffset) % 10
        let monthPillar = "\(stems[monthStemIdx])\(branches[monthBranchIdx])月"

        var refComps = DateComponents()
        refComps.year = 2024
        refComps.month = 1
        refComps.day = 1
        let refDate = gregorian.date(from: refComps) ?? startOfDay
        let dayDiff = gregorian.dateComponents([.day], from: refDate, to: startOfDay).day ?? 0
        let effectiveDayDiff = (hour == 23) ? (dayDiff + 1) : dayDiff
        let dayCycleIdx = safeMod(effectiveDayDiff, 60)
        let dayStemIdx = dayCycleIdx % 10
        let dayBranchIdx = dayCycleIdx % 12
        let dayPillar = "\(stems[dayStemIdx])\(branches[dayBranchIdx])日"

        let hourBranchIdx = ((hour + 1) / 2) % 12
        let ziHourStem = ((dayStemIdx % 5) * 2) % 10
        let hourStemIdx = (ziHourStem + hourBranchIdx) % 10
        let hourPillar = "\(stems[hourStemIdx])\(branches[hourBranchIdx])时"

        let shichenStartHour = (hourBranchIdx == 0) ? 23 : (hourBranchIdx * 2 - 1)
        let minutesInShichen = (hourBranchIdx == 0 && hour == 0) ? (60 + minute) : max(0, (hour - shichenStartHour) * 60 + minute)
        let keIdx = min(7, max(0, minutesInShichen / 15))
        let shichenKeString = "\(branches[hourBranchIdx])时\(keNames[keIdx])"

        let poem = PoemLibrary.poem(
            festival: festival,
            solarTerm: currentTerm.date == startOfDay ? solarTermName : nil,
            season: season,
            date: startOfDay,
            calendar: gregorian
        )

        return SiShiDayModel(
            date: date,
            yearString: yearString,
            monthWeekdayString: monthWeekdayString,
            dayNumberString: dayNumberString,
            shichenKeString: shichenKeString,
            lunarDateString: lunarDateString,
            yearPillar: yearPillar,
            monthPillar: monthPillar,
            dayPillar: dayPillar,
            hourPillar: hourPillar,
            solarTermName: solarTermName,
            solarTermKey: currentTerm.spec.assetKey,
            solarTermCountdown: solarTermCountdown,
            festival: festival,
            season: season,
            poem: poem,
            isToday: isToday
        )
    }
}
