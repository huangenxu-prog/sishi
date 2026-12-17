import Foundation

public enum PoemLibrary {
    private static let byFestival: [TraditionalFestival: DailyPoem] = [
        .chuxi:     DailyPoem(line1: "一夜连双岁，", line2: "五更分二年。", attribution: "—— 除夕守岁"),
        .chunjie:   DailyPoem(lines: ["爆竹声中一岁除，","春风送暖入屠苏。","千门万户曈曈日，","总把新桃换旧符。"], attribution: "—— 王安石《元日》"),
        .yuanxiao:  DailyPoem(line1: "东风夜放花千树，", line2: "更吹落、星如雨。", attribution: "—— 辛弃疾《青玉案·元夕》"),
        .qingming:  DailyPoem(lines: ["清明时节雨纷纷，","路上行人欲断魂。","借问酒家何处有？","牧童遥指杏花村。"], attribution: "—— 杜牧《清明》"),
        .duanwu:    DailyPoem(line1: "轻汗微微透碧纨，", line2: "明朝端午浴芳兰。", attribution: "—— 苏轼《浣溪沙·端午》"),
        .qixi:      DailyPoem(lines: ["银烛秋光冷画屏，","轻罗小扇扑流萤。","天阶夜色凉如水，","卧看牵牛织女星。"], attribution: "—— 杜牧《秋夕》"),
        .zhongqiu:  DailyPoem(line1: "但愿人长久，", line2: "千里共婵娟。", attribution: "—— 苏轼《水调歌头》"),
        .chongyang: DailyPoem(lines: ["独在异乡为异客，","每逢佳节倍思亲。","遥知兄弟登高处，","遍插茱萸少一人。"], attribution: "—— 王维《九月九日忆山东兄弟》"),
        .laba:      DailyPoem(line1: "腊月风和意已春，", line2: "时因散策过吾邻。", attribution: "—— 陆游《十二月八日步至西村》")
    ]

    private static let bySolarTerm: [String: [DailyPoem]] = [
        "大雪": [
            DailyPoem(lines: ["千山鸟飞绝，", "万径人踪灭。", "孤舟蓑笠翁，", "独钓寒江雪。"], attribution: "—— 柳宗元《江雪》")
        ],
        "冬至": [
            DailyPoem(line1: "天时人事日相催，", line2: "冬至阳生春又来。", attribution: "—— 杜甫《小至》")
        ],
        "小寒": [
            DailyPoem(lines: ["墙角数枝梅，","凌寒独自开。","遥知不是雪，","为有暗香来。"], attribution: "—— 王安石《梅花》")
        ],
        "大寒": [
            DailyPoem(lines: ["众芳摇落独暄妍，","占尽风情向小园。","疏影横斜水清浅，","暗香浮动月黄昏。"], attribution: "—— 林逋《山园小梅》")
        ],
        "立春": [
            DailyPoem(line1: "律回岁晚冰霜少，", line2: "春到人间草木知。", attribution: "—— 张栻《立春偶成》")
        ],
        "雨水": [
            DailyPoem(lines: ["好雨知时节，","当春乃发生。","随风潜入夜，","润物细无声。"], attribution: "—— 杜甫《春夜喜雨》")
        ],
        "惊蛰": [
            DailyPoem(line1: "微雨众卉新，", line2: "一雷惊蛰始。", attribution: "—— 韦应物《观田家》")
        ],
        "春分": [
            DailyPoem(line1: "春风如贵客，", line2: "一到便繁华。", attribution: "—— 袁枚《春风》")
        ],
        "清明": [
            DailyPoem(lines: ["梨花风起正清明，","游子寻春半出城。","日暮笙歌收拾去，","万株杨柳属流莺。"], attribution: "—— 吴惟信《苏堤清明即事》")
        ],
        "谷雨": [
            DailyPoem(line1: "诗写梅花月，", line2: "茶煎谷雨春。", attribution: "—— 郑板桥《题画》")
        ],
        "立夏": [
            DailyPoem(lines: ["绿树阴浓夏日长，","楼台倒影入池塘。","水晶帘动微风起，","满架蔷薇一院香。"], attribution: "—— 高骈《山亭夏日》")
        ],
        "小满": [
            DailyPoem(lines: ["梅子金黄杏子肥，", "麦花雪白菜花稀。", "日长篱落无人过，", "惟有蜻蜓蛱蝶飞。"], attribution: "—— 范成大《四时田园杂兴》")
        ],
        "芒种": [
            DailyPoem(line1: "时雨及芒种，", line2: "四野皆插秧。", attribution: "—— 陆游《时雨》")
        ],
        "夏至": [
            DailyPoem(lines: ["毕竟西湖六月中，","风光不与四时同。","接天莲叶无穷碧，","映日荷花别样红。"], attribution: "—— 杨万里《晓出净慈寺送林子方》")
        ],
        "小暑": [
            DailyPoem(lines: ["夜热依然午热同，","开门小立月明中。","竹深树密虫鸣处，","时有微凉不是风。"], attribution: "—— 杨万里《夏夜追凉》")
        ],
        "大暑": [
            DailyPoem(line1: "桂轮开子夜，", line2: "萤火照空时。", attribution: "—— 元稹《咏廿四气诗》")
        ],
        "立秋": [
            DailyPoem(lines: ["乳鸦啼散玉屏空，","一枕新凉一扇风。","睡起秋声无觅处，","满阶梧叶月明中。"], attribution: "—— 刘翰《立秋》")
        ],
        "处暑": [
            DailyPoem(line1: "离离暑云散，", line2: "袅袅凉风起。", attribution: "—— 白居易《早秋曲江感怀》")
        ],
        "白露": [
            DailyPoem(line1: "露从今夜白，", line2: "月是故乡明。", attribution: "—— 杜甫《月夜忆舍弟》")
        ],
        "秋分": [
            DailyPoem(line1: "空山新雨后，", line2: "天气晚来秋。", attribution: "—— 王维《山居秋暝》")
        ],
        "寒露": [
            DailyPoem(line1: "袅袅凉风动，", line2: "凄凄寒露零。", attribution: "—— 白居易《池上》")
        ],
        "霜降": [
            DailyPoem(lines: ["远上寒山石径斜，","白云生处有人家。","停车坐爱枫林晚，","霜叶红于二月花。"], attribution: "—— 杜牧《山行》")
        ],
        "立冬": [
            DailyPoem(lines: ["十月江南天气好，", "可怜冬景似春华。", "霜轻未杀萋萋草，", "日暖初干漠漠沙。"], attribution: "—— 白居易《早冬》节选")
        ],
        "小雪": [
            DailyPoem(lines: ["绿蚁新醅酒，","红泥小火炉。","晚来天欲雪，","能饮一杯无。"], attribution: "—— 白居易《问刘十九》")
        ]
    ]

    /// Special poems are reserved for the festival or solar-term day itself.
    /// Ordinary days use a season-specific permutation indexed by civil date.
    public static func poem(festival: TraditionalFestival?, solarTerm: String?,
                            season: SiShiSeason, date: Date, calendar: Calendar) -> DailyPoem {
        if let festival, let special = byFestival[festival] { return special }
        if let solarTerm, let special = bySolarTerm[solarTerm]?.first { return special }

        let poems = SeasonalPoems.poems(for: season)
        guard !poems.isEmpty else {
            return DailyPoem(lines: ["千山鸟飞绝，", "万径人踪灭。", "孤舟蓑笠翁，", "独钓寒江雪。"], attribution: "—— 柳宗元《江雪》")
        }
        let year = calendar.component(.year, from: date)
        let month = calendar.component(.month, from: date)
        // Fixed anchors precede the corresponding solar-term season boundary.
        // For winter, January/February continue the preceding November's sequence.
        var anchor = DateComponents(year: year, month: 1, day: 1)
        switch season {
        case .spring: anchor.month = 2; anchor.day = 1
        case .summer: anchor.month = 5; anchor.day = 1
        case .autumn: anchor.month = 8; anchor.day = 1
        case .winter:
            anchor.year = month <= 2 ? year - 1 : year
            anchor.month = 11; anchor.day = 1
        }
        let start = calendar.date(from: anchor) ?? date
        let offset = calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: date)).day ?? 0
        // 37 is coprime to 100: different days never repeat within one season.
        // Use the civil year for the rotation so both winter portions in one
        // Gregorian year share the same permutation.
        let index = ((offset * 37 + (year % 100) * 11) % poems.count + poems.count) % poems.count
        return poems[index]
    }
}
