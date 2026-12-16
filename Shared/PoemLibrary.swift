import Foundation

public enum PoemLibrary {
    private static let bySolarTerm: [String: [DailyPoem]] = [
        "大雪": [
            DailyPoem(line1: "孤舟蓑笠翁，", line2: "独钓寒江雪。", attribution: "—— 柳宗元《江雪》"),
            DailyPoem(line1: "晚来天欲雪，", line2: "能饮一杯无。", attribution: "—— 白居易《问刘十九》"),
            DailyPoem(line1: "柴门闻犬吠，", line2: "风雪夜归人。", attribution: "—— 刘长卿《逢雪宿芙蓉山主人》")
        ],
        "冬至": [
            DailyPoem(line1: "天时人事日相催，", line2: "冬至阳生春又来。", attribution: "—— 杜甫《小至》"),
            DailyPoem(line1: "邯郸驿里逢冬至，", line2: "抱膝灯前影伴身。", attribution: "—— 白居易《邯郸冬至夜思家》")
        ],
        "小寒": [
            DailyPoem(line1: "墙角数枝梅，", line2: "凌寒独自开。", attribution: "—— 王安石《梅花》"),
            DailyPoem(line1: "小寒连大吕，", line2: "欢鹊垒新巢。", attribution: "—— 元稹《咏廿四气诗》")
        ],
        "大寒": [
            DailyPoem(line1: "旧雪未及消，", line2: "新雪又拥户。", attribution: "—— 陆游《大寒》"),
            DailyPoem(line1: "疏影横斜水清浅，", line2: "暗香浮动月黄昏。", attribution: "—— 林逋《山园小梅》")
        ],
        "立春": [
            DailyPoem(line1: "律回岁晚冰霜少，", line2: "春到人间草木知。", attribution: "—— 张栻《立春偶成》"),
            DailyPoem(line1: "不知细叶谁裁出，", line2: "二月春风似剪刀。", attribution: "—— 贺知章《咏柳》")
        ],
        "雨水": [
            DailyPoem(line1: "好雨知时节，", line2: "当春乃发生。", attribution: "—— 杜甫《春夜喜雨》"),
            DailyPoem(line1: "天街小雨润如酥，", line2: "草色遥看近却无。", attribution: "—— 韩愈《早春呈水部张十八员外》")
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

    public static func poem(forSolarTerm term: String, dayOffset: Int) -> DailyPoem {
        if let list = bySolarTerm[term], !list.isEmpty {
            return list[dayOffset % list.count]
        }
        return DailyPoem(line1: "孤舟蓑笠翁，", line2: "独钓寒江雪。", attribution: "—— 柳宗元《江雪》")
    }
}
