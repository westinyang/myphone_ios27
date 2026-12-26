# myphone_ios27

iPhone 17 Pro Max（440×956 pt，iOS 27.3.1）系统电话界面的独立复刻，使用公开 SwiftUI 与 Liquid Glass API。主界面包含拨号键盘、输入态、共享设备标识符页和编辑页，并识别 `*#06#`、`*#0000#`。当前视觉基准只针对这一设备和版本。

> 这是独立的演示 App，不是系统 Phone 的替代品。第三方 App 不能替换默认拨号盘、接管蜂窝电话或读取真实 IMEI；绿色呼叫键是外观控件，不呼叫也不弹系统确认框。“通话”“联系人”、搜索按钮和添加联系人图标仅保留外观。

## 已实现范围

- 拨号空闲态：iPhone 17 Pro Max 参考位置的 4×3 圆形玻璃键、纯色绿色通话键、“通话 / 联系人 / 拨号键盘”三项胶囊底栏和独立搜索圆钮。
- 输入态：顶部居中的大号号码、通话键左侧的添加联系人图标、右侧删除键；通话键保持居中，删空后两侧图标消失。
- 按键字体：号码标题使用 SF Pro Display Regular 36（按目标测量微调字距，相邻 `0` 约 22.2 pt）；键数字使用 SF Pro Display Regular 40.7 以达到目标包围盒；键字母使用 SF Pro Display Bold 12、字距 3；`*` 使用 SF Pro 的 U+2217 `∗`，`#` 不是普通文字井号或 SF Symbols 的 `number`，而是按目标轮廓绘制的轻微左倾粗体叉号。三者都按目标包围盒居中。
- 按键反馈：数字在手指按下、尚未抬起时立即输入并开始播放 DTMF 按键音。轻点最少响约 220 ms；按住时声音持续，最长约 1.0 s，松开后约 15 ms 淡出。每个键音是峰值 1.0（RMS 约 0.5）的纯双音正弦波，不做波形限幅或失真处理；通过 `AVAudioPlayer`（`.ambient`、播放器音量 1.0）走媒体输出音量，可调高手机媒体音量以接近原版。按下时（不等待长按识别）数字与玻璃作为一个整体立刻开始弹性放大；玻璃同时启用原生 `.interactive()` 以保留按住拖动的拉伸形变。不额外绘制边框，所以放大时不会出现内圈细线。删除键点按删除一位，长按约 200 ms 后快速连续删除（约 45 ms 一位），不会一次清空。所有拨号键均不主动触发触感。
- 动画性能：十二个玻璃键放在同一个 `GlassEffectContainer` 中；号码标题按长度选择一个字号，每次只构建一份字形，不再用 `ViewThatFits` 同时测量六份；按键说明使用单个 `Text` 而不是逐字 `HStack`。大量输入和长按连删时不会反复创建数百个临时文本视图。`AVAudioSession` 在启动和回前台时预先激活，播放器只在启动时 prepare；所有 `AVAudioPlayer` 的播放、淡出、暂停和播放头重置都在独立串行音频队列，主线程仅提交一条轻量事件，避免音频工作阻塞按键弹簧。
- `*#06#`：自动弹出大尺寸系统 sheet；标题、说明、`IMEI` / `IMEI2` 标签和两条 Code 128 条码。深色模式使用 308×70 pt 的白色条码底板，上下各留 13 pt。
- `*#0000#` 编辑页只保留 IMEI / IMEI2 两项，不再显示序列号（SN）或提示说明文字。
- `*#0000#`：自动弹出编辑页，可编辑 IMEI、IMEI2；就地校验，取消丢弃，保存写入本地 JSON。
- 长按 `0` 输入 `+`；暗码只在输入恰好匹配时触发一次，触发后输入区清空，关闭后重新输完整暗码可再次打开。
- 浅色参考状态、深色标识符页、安全区、辅助功能标签、键盘音与条码底板。

主 App 的 Bundle Identifier 固定为 `com.myphone.ios27`，Target 名为 `Phone`，桌面名称为“电话”。它只在 iOS 27 上运行，iPhone 竖屏，不提供 Mac、iPad、横屏版本。

首次启动使用 Android 版同一组虚构数据：`DEMO-SN-00000001`、`000000000000001`、`000000000000002`。应用没有访问真实设备标识符的 API，也没有网络代码、统计 SDK 或云端同步。条码里的 IMEI 是用户在本机编辑的显示值。

## 无需 Mac 的编译方式

所有编译、测试和未签名 IPA 打包都在 GitHub Actions 的 `xcode-27` macOS runner 上完成。工作流是 [.github/workflows/ios.yml](.github/workflows/ios.yml)，使用 XcodeGen 生成工程，不依赖本机安装 Xcode。

### 自动触发

- 推送到 `main`；
- 创建以 `main` 为目标的 Pull Request；
- 推送形如 `v0.1.0` 的标签。

以上事件都会在 **Actions → iOS Build** 中编译并打包。Pull Request 还会运行完整测试；普通推送和标签默认只打包。手动运行时可以勾选 `run_tests` 额外跑测试。

### 手动触发（推荐）

1. 打开仓库的 **Actions** 页面，选择 **iOS Build**。
2. 点 **Run workflow**，选择要构建的分支（任何功能分支都行）。默认不勾选 `run_tests`，直接编译打包；需要完整验证时再勾选它。再点 **Run workflow**。
3. 等 `Build unsigned IPA` 任务变绿。失败时先看运行概要和任务日志，再下载产物里的 `.xcresult` 与日志。
4. 打开本次运行，在页面底部 **Artifacts** 下载 `phone-<运行号>-<提交>`。解压后可见：
   - `artifacts/Phone-unsigned-<版本>-<运行号>.ipa`
   - `artifacts/Phone-unsigned-<版本>-<运行号>.ipa.sha256`
   - `artifacts/build-info.txt`
   - `build/archive.log`、`build/test.log`、`build/results/*.xcresult`
   - `build/screenshots/<测试结果名>/` 下由 `xcresulttool` 导出的 UI 截图附件

构建号使用 GitHub 运行号，版本号来自 [project.yml](project.yml) 的 `MARKETING_VERSION`。产物是**未签名 IPA**，不能直接拖进“文件”安装；下一步的 Sideloadly 会用你自己的 Apple ID 签名。

工作流不保存 Apple ID、密码、证书、描述文件或 UDID。手动输入或使用账号的步骤都在 Windows 本机完成。

### 工作流检查

- `PhoneTests`：暗码状态机、长度/字符/IMEI 校验、JSON 持久化、布局尺寸规则、Code 128 码数；
- 用经 `zxing-cpp` 独立解码核对的 Code 128 模块位串夹具锁定编码结果；Vision 的条码检测器在 iOS 模拟器中无法建立推理上下文，因此不放在 CI 中作为成败条件；
- `PhoneUITests`：输入、长按 `+`、单删与长按连续删除、暗码后清空、上滑关闭标识符 sheet、关闭重开、编辑取消/校验/保存/重启保留，以及主屏 App 图标截图附件；
- Pull Request 或手动勾选 `run_tests` 时，只在 iPhone 17 Pro Max 参考模拟器上跑完整套件；不再跑其他屏幕尺寸的布局测试。
- 完整测试后打包无签名 archive，并断言 `Info.plist` 的 `CFBundleIdentifier == com.myphone.ios27`。
- Xcode 27 镜像同时装了通用 iOS 27.2 runtime 与只接受 iPhone Duo 的专用 runtime，两者版本号相同；选择脚本必须取通用 runtime，否则创建 iPhone 17 Pro Max 会报 `Incompatible device` 并误用 iPhone Duo。脚本现在会在参考设备不是 iPhone 17 Pro Max 类型时直接失败，不再静默替换。

截图里的 IMEI 是示例内容，不会上传到仓库；参考截图也只保存在本机，没有进入构建产物。

## Windows + Sideloadly 安装

1. 按 Sideloadly 官方说明安装其 Windows 依赖（Apple 设备驱动；若提示缺少驱动，使用 Apple 官方的 Apple Devices 或 iTunes，不要用商店版的精简组件）。
2. 用 USB 连接 iPhone，在手机上选择“信任此电脑”。需要时在 **设置 → 隐私与安全性 → 开发者模式** 打开开发者模式并重启。
3. 打开 Sideloadly，把上一步的 `.ipa` 拖进去，确认设备、Bundle ID 为 `com.myphone.ios27`，输入自己的 Apple ID，点 Start。双重验证按提示完成。
4. 首次启动若被拦，去 **设置 → 通用 → VPN 与设备管理** 信任该开发者。之后直接从桌面打开“电话”。
5. 免费 Personal Team 的签名通常 7 天失效，同时安装的自签 App 数量有限。到期后用同一 Apple ID、同一 Bundle ID 对新的未签名 IPA 重新签名，不能靠改包名续期，否则会换沙盒而看不到原来的自定义值。

签名和真机安装只能在本机完成，CI 或模拟器无法验证 Apple ID 的签名结果。首次建议先用当前提交的 IPA 做一次真机安装确认，再反馈界面截图差异。

## 工程结构

| 路径 | 用途 |
| --- | --- |
| [project.yml](project.yml) | XcodeGen 工程、包名、测试 Target、iOS 27 部署目标 |
| [Phone/App](Phone/App) | App 入口、`PhoneModel`、根视图与 sheet 路由 |
| [Phone/Dialer](Phone/Dialer) | 键盘、输入状态机、拨号页布局与底栏 |
| [Phone/Identifiers](Phone/Identifiers) | 校验、JSON 存储、标识符页、编辑页、Code 128 |
| [Phone/Design](Phone/Design) | 颜色、字体、玻璃 sheet 样式、按键音、布局 token |
| [PhoneTests](PhoneTests) | 单元测试、布局规则与 Code 128 参考夹具 |
| [PhoneUITests](PhoneUITests) | 真机风格交互测试与截图附件 |
| [scripts/package-unsigned-ipa.sh](scripts/package-unsigned-ipa.sh) | 无签名 archive 打包、SHA-256、包名断言 |
| [scripts/make-app-icon.py](scripts/make-app-icon.py) | 把校准后的圆角图标源图扩展为不透明 1024 px AppIcon |
| [scripts/select_simulators.py](scripts/select_simulators.py) | 为 CI 选择通用 iOS runtime 上的 iPhone 17 Pro Max 参考模拟器（排除 iPhone Duo 专用 runtime） |
| [scripts/run-layout-tests.sh](scripts/run-layout-tests.sh) | 可选的手动多尺寸 `testLayoutSmoke` 脚本；当前 CI 不运行 |
| [scripts/export-screenshots.sh](scripts/export-screenshots.sh) | 导出 XCTest 截图附件 |
| [docs/ui-spec.md](docs/ui-spec.md) | 参考图测量、布局规则与尚未覆盖的视觉状态 |

在 Mac 上本地开发时可执行 `brew install xcodegen && xcodegen generate`，然后用 Xcode 打开生成的 `Phone.xcodeproj`。工程不提交生成的 `.xcodeproj`，源文件以 `project.yml` 为准。

## 限制与来源

- 系统状态栏的时间、电量、灵动岛和 Home 指示条由系统绘制，不能由 App 固定成参考图内容。
- 功能限于要求内的两个暗码和拨号外观。没有通话、联系人、最近记录或语音留言实现，也没有读取真实 IMEI 的能力。
- Liquid Glass 的高光、折射等由公开 API 渲染；不能复刻系统 Phone 的私有组件。像素叠图验收对象限定为 iPhone 17 Pro Max、iOS 27.3.1 的四张参考图；当前不保证其他屏幕尺寸或系统版本。编辑页仍没有用户参考图。
- IPA 解包不等于可反编译；系统 Phone 不是普通商店 IPA。本工程不从 IPA 提取图片或二进制，界面图标使用 SF Symbols，字体使用系统字体。桌面 App 图标来自用户提供的 [原始源图](artwork/AppIconSource.webp)；[v2 源图](artwork/AppIconSource-v2.png) 对照真机系统 Phone 图标减薄并减弱了上下边缘的白色高光，保留原图标的绿色渐变、听筒形状和透明圆角。再由 [转换脚本](scripts/make-app-icon.py) 扩展为不透明 1024 px AppIcon。分发前请自行确认该图标的权利归属。
- Code 128 的符号宽度表参考 ZXing，归属与许可证见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

参考：[Apple Liquid Glass 自定义视图](https://developer.apple.com/documentation/swiftui/applying-liquid-glass-to-custom-views) · [GitHub Xcode 27 runner](https://github.blog/changelog/2026-10-16-xcode-27-runner-image-generally-available/) · [Sideloadly](https://github.com/SideloadlyiOS/Sideloadly-Download)
