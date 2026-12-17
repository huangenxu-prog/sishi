# 四时 (SiShi) — 完整版（含全部 32 幅天青水墨底画 + 高清图标）

本工程包已集成全部视觉资源与源码，无需再手动配图或修改代码，解压推送到 GitHub 即可由 GitHub Actions 自动编译出无签名 `.ipa`。

## 已内置内容
- **完整 SwiftUI 主应用（`SiShi/`）**：修复了 iOS 原生宋体 PostScript 名称（`STSongti-SC-Regular` / `Bold`）、灵动岛顶部安全区、右侧三列竖排行距，并内置物理卷页翻书动效（`UIPageViewController(.pageCurl)`）与右下角隐形胶囊 `•••`。
- **iOS 原生桌面小组件（`SiShiWidget/`）**：支持中号（4×2）与小号（2×2），共享同一套 `Assets.xcassets`，每刻（15 分钟）自动刷新时辰刻数，每日 `00:00` 准时翻页。
- **离线历法引擎（`Shared/`）**：农历、四柱八字、二十四节气倒计时、十二时辰八刻漏，以及 `传统节日 > 二十四节气 > 四季` 诗画联动优先级。
- **全套天青宣纸水墨画与高清图标（`SiShi/Assets.xcassets/`）**：
  - 高清 1024×1024 宋式「四时」应用图标（`AppIcon.appiconset`）
  - 24 节气水墨底画（`art_term_*`，1280×720）
  - 9 大传统节日专属底画（`art_festival_*`，除夕、春节、元宵、清明、端午、七夕、中秋、重阳、腊八）
  - 4 幅四季兜底底画（`art_season_*`）

## 上传与出包步骤
1. 解压本压缩包，将全部文件（**注意包含隐藏目录 `.github/`**）上传/推送到你的 GitHub 仓库根目录并覆盖旧文件。
2. 打开仓库 **Actions** 页面，等待 `Build SiShi Unsigned IPA` 运行完成（约 2–3 分钟）。
3. 在运行结果底部的 **Artifacts** 下载 `SiShi-unsigned-ipa`，解压即得 `SiShi-unsigned.ipa`。
