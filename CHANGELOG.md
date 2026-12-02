# 版本演进

选择平台查看主要版本。当前安装包见[首页下载表](README.md#下载与版本)。

[Mac · CommandV](#commandv) · [Windows · CtrlV](#ctrlv) · [iPhone · CommandC](#commandc) · [Android · CtrlC](#ctrlc)

## CommandV

Mac 接收端。收到后在目标应用按 **Command+V** 粘贴。

- **1.0.0** 为 Apple 芯片和 Intel Mac 分别提供原生 ZIP，支持 macOS Ventura 13 或更新版本。扫码配对后可接收单张图片、图集和视频。[GitHub 下载](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/commandv-macos-v1.0.0)
- **0.4.12** 预发行加入 Apple 芯片包，「我的设备」可查看手机的实际连接状态。两种芯片均通过配对、传输和剪贴板自检。[双架构记录](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/commandv-macos-v0.4.12)
- **0.4.11** 预发行将兼容设备的图集上限提高至 99 张。在 Mac 上，超过 10 张的图集可以作为一个文件夹粘贴到 Finder。[图集更新记录](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/receivers-v0.4.11)
- **0.4.10** 首次在 Intel Mac 上跑通从 iPhone 收图，在 2017 款 MacBook Pro 上完成配对、单图接收和跨应用粘贴。

## CtrlV

Windows 接收端。收到后在目标应用按 **Ctrl+V** 粘贴。

- **1.0.0** 以 CtrlV 1.0.0 发布 Windows x64 安装包，沿用 0.4.13 的精简视频工具和局域网 APK 下载功能。[GitHub 下载](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/windows-v1.0.0)
- **0.4.13** 将安装包从 198.8 MB 减至 140.7 MB，保留手机 MP4 的时长、尺寸及旋转方向检查，内置 CtrlC Android 1.0.0。[安装包瘦身记录](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/windows-v0.4.13)
- **0.4.11–0.4.12** 预发行先支持最多 99 张图片按序粘贴，随后改为显示手机的实际连接状态。[图集更新](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/receivers-v0.4.11) · [设备状态更新](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/receivers-v0.4.12)
- **0.4.9–0.4.10** Windows 接收端定名为 CtrlV，升级保留配对、配置和缓存。0.4.10 更新了安装包内供手机下载的 CtrlC。[0.4.9](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/v0.4.9) · [0.4.10](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/v0.4.10)
- **0.4.8** 首次在 GitHub 提供 Windows 安装包，此时已支持单图、图集和 30 秒以内的短视频。[首次公开下载](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/v0.4.8)

## CommandC

iPhone 发送端，通过 App Store 分发。[App Store 版本记录](https://apps.apple.com/cn/app/commandc/id6835768173)

- **1.1** 打开 App 时自动连接上次配对的电脑，电脑地址变更后可重新识别。连拍与连续截屏共用 1–99 张的上限。长按灵动岛后点「查看」可返回 App，录屏中点击会结束录制并开始保存。主 App 和系统分享均支持英文。
- **1.0** 首个 App Store 版本，支持扫码配对、拍照、连拍、相册选择和系统分享。配有灵动岛的兼容 iPhone 可跨 App 采集屏幕，查看后整组发送。

## CtrlC

Android 发送端，提供 arm64 APK。

- **1.0.0** 首页标清相册、截屏和录屏入口，连拍显示张数，配对页将扫码置于首位。预览显示目标电脑、发送按钮和当前缩略图。沿用原安装身份和签名。[GitHub 下载](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/android-v1.0.0)
- **0.4.13** 预发行支持打开或回到前台时自动连接上次使用的电脑。[自动重连记录](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/android-v0.4.13)
- **0.4.9–0.4.10** 手机端短暂使用 CtrlV 名称，随后定名 CtrlC，桌面图标、分享入口和采集通知同步更新。覆盖安装可保留原配对。[0.4.9](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/v0.4.9) · [0.4.10](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/v0.4.10)
- **0.4.8** 首次公开提供 APK。连拍途中可以单独发送相册素材、截屏或录屏，完成后继续原来的连拍。[首次公开下载](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/v0.4.8)

## 按日期查阅

以下记录保留各版本发布当时的功能、分发范围和验收结果。

## 2026-12-02 · CtrlV Windows 0.4.13

- Windows x64 安装包从 198.8 MB 减至 140.7 MB，下载量减少约 29%。精简后的视频工具仍可读取手机 MP4 的时长、尺寸和旋转方向。
- 安装包内含 CtrlC Android 1.0.0。手机可从电脑配对窗口提供的局域网地址直接下载。

## 2026-11-25 · CtrlC Android 1.0.0

- [Android 1.0.0 正式发布](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/android-v1.0.0)。首页标清相册、截屏和录屏入口，连拍显示当前张数，配对页把扫码置于首位。
- 照片、视频和图集预览显示目标电脑，右上提供「发送」，图集高亮当前缩略图。
- 沿用原安装身份和签名，可覆盖已有版本。打开时自动尝试连接上次配对的电脑。

## 2026-11-25 · CommandC iPhone 1.1 正式版

- [App Store 免费版 1.1](https://apps.apple.com/us/app/commandc/id6835768173) 已在中国大陆以外的店面上线。打开 App 时自动连接上次配对的电脑，验证通过后保存其新地址。
- 连拍与连续截屏共用 1–99 张的上限。点击灵动岛「查看」回 App，录屏中点击会结束录制并开始保存。主 App 和系统分享已支持英文。
- TestFlight 1.1（80）另外测试连续截屏收片、数字滚动及由系统控制的短暂展开提示。实际呈现待真机复测。

## 2026-11-24 · CommandV macOS 0.4.12 双架构预发行

- [CommandV 0.4.12](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/commandv-macos-v0.4.12) 提供 Apple 芯片与 Intel 原生 ZIP，最低 macOS Ventura 13。两架构均通过配对、传输及剪贴板自检，尚未经过 Apple 公证。
- 显示已配对手机的实际连接状态。超过 10 张的图集可作为一个文件夹粘贴。

## 2026-11-23 · Windows 0.4.12 与 Android 0.4.13 预发行

- [Windows CtrlV 0.4.12](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/receivers-v0.4.12) 按实际认证连接显示手机状态，支持最多 99 张的图集。
- [Android CtrlC 0.4.13](https://github.com/Flechazo-YQ/suishouchuan/releases/tag/android-v0.4.13) 在打开或回到前台时自动连接上次选中的电脑。新版仍可连接已配对的 0.4.10 接收端。

## 早期开发与验收记录

![Windows、Android、iPhone 和 Mac 的版本迭代历史图](docs/images/version-history.png)

## Apple 端 · 2026-11-20

- **CommandV 0.4.10 Intel 测试版**。增加 macOS Ventura 接收端，沿用局域网配对与传输协议。单图写入系统图片剪贴板，图集和视频写入文件剪贴板。已在 2017 Intel MacBook Pro 验证 iPhone 照片接收及跨应用粘贴。GitHub Intel 自动测试验证单图和 10 张有序文件剪贴板。测试包尚未完成 Apple 公证。
- **CommandC 1.0（31）**。TestFlight 内测从构建 14 的配对、拍照和系统分享，迭代到构建 20 的连拍，构建 23 的灵动岛截屏，构建 25 的「长按灵动岛」引导，构建 27 的相册视频和构建 29 的截取计数。构建 31 将主应用、系统分享、灵动岛和快捷指令统一为 CommandC。[iPhone 操作说明](docs/IOS.md)

## 0.1.0 · 2026-11-14 · 跑通手机到电脑

- 建立Windows托盘接收端与Android发送端。
- 扫码配对、默认电脑、局域网HTTPS、证书校验、mDNS发现。
- 拍照/系统图片分享 → 电脑剪贴板 → 用户Ctrl+V；非激活小预览。
- 请求去重，区分已接收与已复制。

先解决必须绕经微信文件传输助手的问题，以单图为主。

## 0.2.0 · 2026-11-14 · 首页变成相机

- 镜头风格图标、黑色相机首页、九宫格参考线。
- 短按拍照、长按录像、松手结束；预览、重拍和确认上传。
- 顶部显示电脑，未配置时扫码配对；视频以文件发到电脑。
- 这一阶段的时长和缓存策略，后续由0.3.0统一调整。

## 0.2.1 · 2026-11-14 · 兼容性与复制状态

- 修正Android API版本检查、旋转处理和构建路径。
- 增加剪贴板回读、重试及重新复制状态更新。
- 构建、静态检查和产物一致性通过；当时未单独完成全部安装实测，后续由0.3.x继续验收。

## 0.3.0 · 2026-11-14 · 100MB缓存与30秒上限

- 照片、视频、缩略图统一100MB，取消旧20项/24小时策略。
- 新素材先复制确认，旧素材后台按接收先后回收。
- 手机只存私有临时文件，成功/放弃后删除，重启清理遗留。
- 相机录像限制30秒，超限明确拒绝。

解决素材越积越多和长视频占用的问题。

## 0.3.1 · 2026-11-14 · 真正能粘贴才报成功

- Windows改用原生剪贴板序号及图片/文件格式回读校验。
- 锁屏、拒绝访问或写入失败不再误报已复制。
- Android沿用0.3.0，主要修改电脑端；解锁后的跨进程粘贴复验通过。

## 0.4.0 · 2026-11-14 · 图集、相册多选、连拍和连续截屏

- 每组最多10张独立图片，整组一次提交文件剪贴板。
- 相册多选、系统多图分享在确认选择后自动发送。
- 连续拍照收集整组，悬浮连续截屏不调用手机系统截图面板。
- 图集整组缓存和淘汰，保护当前剪贴板文件。
- Codex桌面端实测一次Ctrl+V出现01–10共十张独立图片。

## 0.4.1 · 2026-11-14 · 明确截屏操作，加入录屏

- 数字计数短条改为「截一张 / 录屏 / 查看图片」。
- 拖动提示、右上关闭、闪屏与缩略图反馈。
- 截图先回App预览/移除再发送；相册继续自动发送。
- 新增30秒无声录屏；早期控制与画面问题继续在后版修复。

## 0.4.2 · 2026-11-14 · 稳定取得静止页面

- 修正屏幕帧保留，减少「未取得屏幕画面」。
- 桌面与设置页连续截图、闪屏及预览通过实测。
- 受系统保护的相册画面不属于可绕过范围。

## 0.4.3 · 2026-11-14 · 录屏可见、可停止

- 增加计时浮窗和主动停止按钮，保留30秒自动停止与预览确认。
- 后续发现部分设备录屏只含屏幕左上区域，此版不作为推荐安装版本。

## 0.4.4 · 2026-11-14 · 修复录屏裁切

- 采集和编码使用对应屏幕尺寸，修复右侧/底部丢失。
- 调整编码码率，保留主动停止和30秒限制。
- 整屏文件、主动停止实测通过；预览拉伸和自动停止尾帧在下一版继续修正。

## 0.4.5 · 2026-11-14 · 录屏比例与30秒收尾

- 视频预览按原宽高比显示。
- 处理部分小米设备停止后的尾帧延长，后台无重编码收尾到30秒。
- 主动停止、30秒自动停止、确认上传、文件剪贴板、临时文件清理实测通过。
- 性能仍有波动，不承诺视频都在3秒内传完。

## 0.4.6 · 2026-11-15 · 相机布局与滑动切换

- 左边相册图标、中间快门、右边独立截屏/录屏。
- 拍摄/连拍分开，点击或左右滑动切换，带过渡动画。
- 当时为防素材覆盖，存在连拍草稿时锁住部分入口；0.4.8将其改为保留原组后允许进入。

## 0.4.7 · 2026-11-15 · 图集预览一键确认发送

- 大图预览右上直接「确认并发送」。
- 删除先下方确认、再右上发送、再弹窗的多余步骤。
- 取景仍先查看N张；忙碌时禁用重复提交，失败保留请求ID重试。

## 0.4.8 · 2026-11-15 · 连拍保留，新素材独立处理

- 连拍已有照片时相册、截屏/录屏入口仍可用。
- 原连拍保留，相册只发新选择，截图/录屏独立预览和发送。
- 待发入口可来回查看，取消选择不丢原图，完成当前项恢复原组。
- 成功只清理对应临时文件，其他待发组继续保留，电脑100MB规则不变。
- 27项自动化测试通过；安装后实测相册、截图、录屏、原连拍四次独立发送及原生剪贴板。

参考实测：小相册图0.3秒、截图1.3秒、17.75秒录屏4.3秒、两张连拍4.5秒。结果随设备和网络变化。

## 0.4.8 时的后续计划

当时规划了 iPhone App 与分享扩展，后续由 CommandC 1.0 实现。跨公网传输、自动粘贴和多电脑同时接收未列入 0.4.8。

## 0.4.9 · 2026-11-17 · Android / Windows 改名 CtrlV

- Android 桌面名称、系统分享入口、采集通知与引导文案改为 CtrlV。
- Windows 窗口、托盘、快捷方式、安装包与内置 APK 改为 CtrlV。
- 沿用原 Android 包名和发行签名、Windows 安装身份与数据目录，保留原配对；开机启动改用新程序路径。
- APK 文件名为 `CtrlV-0.4.9-android-arm64.apk`，Windows 安装包为 `CtrlV-Setup-0.4.9.exe`。
- iPhone 版计划使用 CommandV；此次不包含 iOS 安装包或 App Store 上架。
- 拍摄、图集、截屏录屏、100 MB 混合缓存与 30 秒录制上限保持原行为。

## 0.4.10 · 2026-11-18 · 按设备统一命名

- Windows 接收端为 CtrlV，Android 手机端显示为 CtrlC，iPhone 为 CommandC，Mac 版预留 CommandV。
- Android 启动器、系统分享、截屏录屏提示和 APK 文件名同步更新。Windows 内置新版 CtrlC APK，安装身份与局域网配对沿用。
- iPhone 主应用、分享扩展、灵动岛及快捷指令显示 CommandC，保留原 Bundle ID 和共享 Keychain。
