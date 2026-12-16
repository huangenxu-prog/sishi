# 四时 (SiShi) — 宋式极简 iOS 台历

完全离线、零定位、零第三方依赖的原生 SwiftUI + WidgetKit 台历应用。

## 核心特性
- **宋式天青宣纸视觉**：清冷宣纸底纹、极细界栏、`十二月 · 星期三` 居中顶栏与隐于左上角的年份。
- **完整传统历法引擎**：离线精确推算农历、四柱八字（立春换年、节气五虎遁月、儒略日干支、五鼠遁时）、十二时辰与刻漏（如 `巳时五刻`）、二十四节气倒计时。
- **真实翻书动效**：基于 `UIPageViewController(.pageCurl)` 的物理卷页翻书手感，支持左右翻阅前后任意日期，右下角隐形胶囊 `•••` 可择日或一键回到今日。
- **iOS 桌面小组件**：内置中号（4×2）与小号（2×2）原生 `WidgetKit` 小组件，每刻（15 分钟）自动刷新时辰，每日 `00:00` 自动翻页。

## GitHub Actions 云端自动编译 `.ipa`
1. 将本压缩包解压后的全部文件（注意包含隐藏目录 `.github/workflows/build.yml`）推送到你的 GitHub 仓库根目录。
2. 打开仓库的 **Actions** 页面，工作流 `Build SiShi Unsigned IPA` 会自动运行（也可手动点 `Run workflow`）。
3. 等待约 2–3 分钟编译完成后，在本次运行底部的 **Artifacts** 中下载 `SiShi-unsigned-ipa`，解压即得无签名 `SiShi-unsigned.ipa`，可直接导入 SideStore / LiveContainer / 轻松签自签安装。

## 替换高精图标（可选）
如需换上前面定稿的带四君子边纹「四时」图标，只需将 1024×1024 的 PNG 覆盖到：
`SiShi/Assets.xcassets/AppIcon.appiconset/AppIcon.png`
重新 push 即可自动编出新包。
