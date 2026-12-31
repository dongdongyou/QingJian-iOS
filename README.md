# 青笺 QingJian · iOS App

把前面确认的毛玻璃笔记界面做成了可编译运行的 SwiftUI 工程。纯原生、无任何第三方依赖，同一 target 多平台：iPhone / iPad 支持 iOS 17.0+，Mac 为原生 macOS 应用（macOS 14.0+）。

## 已实现的功能

**笔记页**
- 日期与按时段变化的问候语（早上好 / 上午好 / 下午好 / 晚上好，小林）
- 搜索入口是分类标签「生活」后面的放大镜玻璃芯片（不再有常驻文字搜索框）：点击后标签行切换为胶囊玻璃搜索框并自动聚焦——搜索框宽度是内容列的一半、水平居中、中性玻璃无高亮边框，右侧「取消」收起回到标签行；输入停顿约 0.24 秒后下方自动弹出与其等宽的毛玻璃「搜索建议」面板（最多 4 条、命中文字高亮、显示匹配数），轻点打开对应笔记
- 实时搜索：范围覆盖标题、摘要、分类、日期与正文 / 待办条目，标题与摘要里的命中词用薄荷色高亮
- 分类筛选胶囊（全部 / 灵感 / 工作 / 生活），可与搜索叠加
- 结果计数行、一键清空、无结果提示与「清空搜索」按钮
- 笔记卡片：统一尺寸（所有卡片等高同宽，标题 1 行、摘要固定预留 2 行，超出截断，不随文本多少变高/变宽）；置顶图钉、摘要、日期、分类标签；当前打开的笔记呈薄荷色选中态；**向左拖动卡片（Mac 端也支持触控板双指向左横滑，向右滑则收起）会露出右侧的「删除」按钮**（珊瑚色玻璃胶囊，与卡片之间留 10pt 间距，高度与卡片完全一致），点击即删除该笔记；同一时间只展开一行，点卡片或切换分类会收起
- 删除后底部弹出玻璃轻提示「已删除「标题」 撤销」，带 5 秒倒计时细条（`UndoToast`）：5 秒内点「撤销」可把笔记还原到原位置，超时自动退场；`NoteStore.pendingDeletion` 负责保留与定时清理

**写点什么 / 详情页**
- 新建草稿：顶部提供「灵感 / 工作 / 生活」三个分类胶囊（默认「灵感」，点选即可切换，已选中的以薄荷色高亮）；空标题带闪烁光标占位，正文为可输入的 `TextEditor`；点「完成」或返回时，非空草稿按所选分类保存为新笔记并插入列表顶部；编辑已有笔记时也可点分类胶囊改分类并自动保存
- 已有笔记：标题可直接编辑并自动保存；正文段落里的 `*强调*` 渲染为薄荷色高亮；引用块带左侧竖线；待办清单可点击勾选 / 取消（带删除线）
- 「快速插入」四个入口均已可用，点击会把对应块追加到当前笔记（草稿或已有笔记，已有笔记即时保存）：
  - **待办**：插入玻璃待办清单，可勾选、可直接编辑条目文字、点「＋ 添加待办」继续加条目
  - **引用**：插入带薄荷竖线的引用块，直接输入引用文字
  - **标签**：插入标签块，回车或点「添加」生成可移除的 `#标签` 胶囊，支持空格 / 逗号一次输入多个
  - **图片**：调起系统照片选择器，选图后在后台压缩（长边 ≤1440、JPEG 0.8）保存为图片块并以圆角卡片展示
  - 每个插入的块右上角都有「×」可移除；草稿里空白的块在保存时会自动丢弃

**我的**
- 资料卡（无头像，仅昵称与记录天数 / 笔记数）、三张统计卡（笔记、标签、连续天数）、偏好设置列表、版本号

**共同特性**
- 整套毛玻璃材质：底层柔和彩色光斑 + `.ultraThinMaterial` 卡片，卡片 / 标签 / 搜索框 / 底栏统一材质
- 自定义底部导航（笔记 / 写点什么 / 我的），选中项薄荷绿 + 小圆点指示
- 数据本地持久化：`Application Support/QingJian/notes.json`，首次启动写入 5 篇示例笔记
- 尊重「减弱动态效果」：关闭光标闪烁

## 目录结构

```
QingJian/
├── QingJian.xcodeproj            # Xcode 工程（含共享 Scheme）
└── QingJian/
    ├── QingJianApp.swift         # App 入口
    ├── Models/
    │   ├── Note.swift            # Note / NoteBlock / TodoItem 与日期工具
    │   ├── SampleNotes.swift     # 5 篇示例笔记
    │   └── NoteStore.swift       # 状态、搜索筛选、草稿保存、JSON 持久化
    ├── Support/
    │   ├── Theme.swift           # 薄荷绿配色、毛玻璃卡片修饰器、光斑背景
    │   └── RichText.swift        # 搜索命中高亮与 *强调* 解析
    ├── Views/
    │   ├── RootView.swift        # 三页切换 + 底栏挂载
    │   ├── BottomBar.swift       # 自定义底部导航
    │   ├── NotesListView.swift   # 列表页（自动聚焦、搜索建议、分类、列表）
    │   ├── NoteCardView.swift    # 笔记卡片
    │   ├── EditorView.swift      # 新建 / 详情编辑页
    │   ├── MeView.swift          # 我的
    │   └── Components.swift      # MintTag / BlinkingCaret / InsertChip 等
    └── Assets.xcassets           # AccentColor、1024 AppIcon（已生成）
```

## 运行

1. 用 Xcode 打开 `QingJian.xcodeproj`（Xcode 16 及以上，本机用 Xcode 27.3 验证通过）。
2. 选择任意 iPhone 模拟器，按 `⌘R` 运行。
3. 首次运行若需真机调试：在 target `QingJian` → Signing & Capabilities 中选择自己的 Apple Developer Team；`PRODUCT_BUNDLE_IDENTIFIER` 默认是 `com.qingjian.notes`，上架前改成自己账号下唯一的 Bundle ID。

命令行构建（可选）：

```bash
xcodebuild -project QingJian.xcodeproj -scheme QingJian \
  -destination 'platform=iOS Simulator,name=iPhone 17' build
```

## 在 Mac 上运行（原生 macOS）

同一个 target 同时支持 iOS 与 macOS，Mac 端是原生 SwiftUI 应用（不是 Catalyst 转制，也不是 iPhone 窗口放大）。

1. Xcode 顶部设备列表选择 **My Mac**，按 `⌘R` 运行（首次以本机签名自动构建，无需开发者账号）。
2. 命令行构建：
   ```bash
   xcodebuild -project QingJian.xcodeproj -scheme QingJian -destination 'platform=macOS' build
   ```
3. Mac 窗口默认 1024×760 宽屏（最小 760×600），隐藏标题栏、红绿灯浮在整窗渐变上；内容区 560pt 居中，两侧是铺满整窗的薄荷 / 蓝天 / 淡紫 / 暖橘氛围光斑；三页导航、自动聚焦搜索与搜索建议、编辑页、我的都在，直接用键盘输入，`⌘Q` 退出。
4. UIKit 相关代码（`UIAccessibility`、`UIApplication` 收键盘、`.scrollDismissesKeyboard`、`.textInputAutocapitalization`）已用 `#if canImport(UIKit)` / `#if os(iOS)` 做了条件编译，macOS 下走 AppKit / SwiftUI 通用实现。
5. 想单独分发 Mac 版：Product → Archive → Distribute App → Direct Distribution（或 Mac App Store）；在 Signing & Capabilities 里选好 Team，需要沙盒的话勾上 App Sandbox。

## 部署到 iPhone / App Store

- **真机直装**：Xcode 连接 iPhone，选设备后 `⌘R`（需在设备上信任开发者证书）。
- **TestFlight / App Store**：菜单 Product → Archive → Distribute App → App Store Connect；先在 App Store Connect 创建 App（Bundle ID 与工程一致），上传构建版本后即可走 TestFlight 内测或提交审核。截图、隐私说明（本 App 不联网、不收集数据）按 App Store Connect 要求填写即可。

## Liquid Glass（macOS 27 风格玻璃 UI）

界面材质已升级为系统原生的 Liquid Glass：

- macOS 26+ / iOS 26+ 下，所有卡片、搜索框、分类胶囊、笔记卡片、待办面板、编辑页按钮和底部导航统一走 SwiftUI 的 `.glassEffect(.regular …)`（选中态 `.tint(mint)`），带真实的折射、高光边与交互反馈；更老的系统自动回落到原来的毛玻璃材质。
- 底部导航为**悬浮玻璃栏**（带投影、三个入口：笔记 / 写点什么 / 我的）：宽度与内容列一致（Mac 上 520pt 对齐卡片、iPhone 上贴近满宽减 20 边距）。
- 玻璃透明度调节在「我的 → 偏好设置 → 玻璃透明度」里：滑杆可在 15%–100% 之间实时调节所有玻璃面板的通透程度（≤38% 时材质切到更通透的系统 `.clear` 玻璃，高值叠加白色 tint 更厚实），设置自动记住。
- 搜索框改为胶囊形玻璃输入框，搜索建议面板为圆角玻璃浮层。
- Mac 窗口隐藏标题栏（`.hiddenTitleBar`），红绿灯按钮直接浮在铺满整窗的薄荷/天蓝/淡紫/暖橘氛围渐变上，窗口更通透、更有 macOS 27 的整块玻璃感。
- 背景光斑重新调过位置与浓度，让玻璃面板能折射出颜色，而不是落在纯白上显得发灰。

## iOS 滚动性能

- 列表卡片（数量多、随滚动逐帧移动）与左滑露出的删除按钮在 iOS 上用轻量磨砂材质（`.ultraThinMaterial` + 色调 + 细描边，无投影）绘制，避免每张卡片每帧重新合成 Liquid Glass，也保证删除按钮是等宽等圆角的规整圆角矩形；分类胶囊、搜索框、底部导航、编辑页按钮等浮动控件仍保留原生 `.glassEffect`。macOS 端卡片与删除按钮保持原 Liquid Glass 外观。
- 去掉背景光斑上那层全屏 `blur(52)`，改为更大的径向渐变并 `drawingGroup()` 一次性栅格化，省掉每帧的全屏离屏渲染。
- 去掉笔记列表 `ScrollView` 上用于收起搜索建议的 `DragGesture`（滚动时已通过键盘收起与失焦自动关闭建议面板），避免与系统滚动手势争抢；行内删除按钮只在左滑露出时创建，未展开时不渲染隐藏的玻璃按钮。
- 卡片高度用 `onGeometryChange` 测量，只在尺寸变化时更新。

## 说明

- 验证环境为沙箱，命令行构建时用了 `OTHER_SWIFT_FLAGS='-disable-sandbox'` 以允许 SwiftUI 宏插件启动；在 Xcode 里正常打开工程运行**不需要**这个参数，工程文件里也没有写入它。
- 界面固定为浅色模式（与设计稿一致，Info.plist 中 `UIUserInterfaceStyle = Light`）。
- 示例数据存在 `Application Support/QingJian/notes.json`；卸载 App 或删除该文件后重新启动会恢复初始 5 篇笔记。
