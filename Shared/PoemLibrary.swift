import Foundation

public enum PoemLibrary {
    private static let byFestival: [TraditionalFestival: DailyPoem] = [
        .chuxi:     DailyPoem(line1: "一夜连双岁，", line2: "五更分二年。", attribution: "—— 除夕守岁"),
        .chunjie:   DailyPoem(line1: "爆竹声中一岁除，", line2: "春风送暖入屠苏。", attribution: "—— 王安石《元日》"),
        .yuanxiao:  DailyPoem(line1: "东风夜放花千树，", line2: "更吹落、星如雨。", attribution: "—— 辛弃疾《青玉案·元夕》"),
        .qingming:  DailyPoem(line1: "清明时节雨纷纷，", line2: "路上行人欲断魂。", attribution: "—— 杜牧《清明》"),
        .duanwu:    DailyPoem(line1: "轻汗微微透碧纨，", line2: "明朝端午浴芳兰。", attribution: "—— 苏轼《浣溪沙·端午》"),
        .qixi:      DailyPoem(line1: "银烛秋光冷画屏，", line2: "轻罗小扇扑流萤。", attribution: "—— 杜牧《秋夕》"),
        .zhongqiu:  DailyPoem(line1: "但愿人长久，", line2: "千里共婵娟。", attribution: "—— 苏轼《水调歌头》"),
        .chongyang: DailyPoem(line1: "遥知兄弟登高处，", line2: "遍插茱萸少一人。", attribution: "—— 王维《九月九日忆山东兄弟》"),
        .laba:      DailyPoem(line1: "腊月风和意已春，", line2: "时因散策过吾邻。", attribution: "—— 陆游《十二月八日步至西村》")
    ]

    private static let bySolarTerm: [String: [DailyPoem]] = [
        "大雪": [
            DailyPoem(line1: "孤舟蓑笠翁，", line2: "独钓寒江雪。", attribution: "—— 柳宗元《江雪》"),
            DailyPoem(line1: "晚来天欲雪，", line2: "能饮一杯无。", attribution: "—— 白居易《问刘十九》")
        ],
        "冬至": [
            DailyPoem(line1: "天时人事日相催，", line2: "冬至阳生春又来。", attribution: "—— 杜甫《小至》")
        ],
        "小寒": [
            DailyPoem(line1: "墙角数枝梅，", line2: "凌寒独自开。", attribution: "—— 王安石《梅花》")
        ],
        "大寒": [
            DailyPoem(line1: "疏影横斜水清浅，", line2: "暗香浮动月黄昏。", attribution: "—— 林逋《山园小梅》")
        ],
        "立春": [
            DailyPoem(line1: "律回岁晚冰霜少，", line2: "春到人间草木知。", attribution: "—— 张栻《立春偶成》")
        ],
        "雨水": [
            DailyPoem(line1: "好雨知时节，", line2: "当春乃发生。", attribution: "—— 杜甫《春夜喜雨》")
        ],
        "惊蛰": [
            DailyPoem(line1: "微雨众卉新，", line2: "一雷惊蛰始。", attribution: "—— 韦应物《观田家》")
        ],
        "春分": [
            DailyPoem(line1: "春风如贵客，", line2: "一到便繁华。", attribution: "—— 袁枚《春风》")
        ],
        "清明": [
            DailyPoem(line1: "梨花风起正清明，", line2: "游子寻春半出城。", attribution: "—— 吴惟信《苏堤清明即事》")
        ],
        "谷雨": [
            DailyPoem(line1: "诗写梅花月，", line2: "茶煎谷雨春。", attribution: "—— 郑板桥《题画》")
        ],
        "立夏": [
            DailyPoem(line1: "绿树阴浓夏日长，", line2: "楼台倒影入池塘。", attribution: "—— 高骈《山亭夏日》")
        ],
        "小满": [
            DailyPoem(line1: "夜莺啼绿柳，", line2: "皓月醒长空。", attribution: "—— 欧阳修《五绝·小满》")
        ],
        "芒种": [
            DailyPoem(line1: "时雨及芒种，", line2: "四野皆插秧。", attribution: "—— 陆游《时雨》")
        ],
        "夏至": [
            DailyPoem(line1: "接天莲叶无穷碧，", line2: "映日荷花别样红。", attribution: "—— 杨万里《晓出净慈寺送林子方》")
        ],
        "小暑": [
            DailyPoem(line1: "竹深树密虫鸣处，", line2: "时有微凉不是风。", attribution: "—— 杨万里《夏夜追凉》")
        ],
        "大暑": [
            DailyPoem(line1: "桂轮开子夜，", line2: "萤火照空时。", attribution: "—— 元稹《咏廿四气诗》")
        ],
        "立秋": [
            DailyPoem(line1: "乳鸦啼散玉屏空，", line2: "一枕新凉一扇风。", attribution: "—— 刘翰《立秋》")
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
            DailyPoem(line1: "停车坐爱枫林晚，", line2: "霜叶红于二月花。", attribution: "—— 杜牧《山行》")
        ],
        "立冬": [
            DailyPoem(line1: "醉看墨花月白，", line2: "恍疑雪满前村。", attribution: "—— 李白《立冬》")
        ],
        "小雪": [
            DailyPoem(line1: "绿蚁新醅酒，", line2: "红泥小火炉。", attribution: "—— 白居易《问刘十九》")
        ]
    ]

    public static func poem(festival: TraditionalFestival?, solarTerm: String, dayOffset: Int) -> DailyPoem {
        if let festival, let special = byFestival[festival] {
            return special
        }
        if let list = bySolarTerm[solarTerm], !list.isEmpty {
            return list[dayOffset % list.count]
        }
        return DailyPoem(line1: "孤舟蓑笠翁，", line2: "独钓寒江雪。", attribution: "—— 柳宗元《江雪》")
    }
}
