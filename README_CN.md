# PlayCover User Plugins

[English](README.md) | [简体中文](README_CN.md)

供 PlayCover / PlayTools 加载的游戏用户插件。源码按游戏放在 `games/` 下，每个插件独立构建为 `.dylib`，通过对应游戏的自定义插件设置加载。

## 插件列表

| 游戏 | Bundle ID | 功能 | 源码 | 下载 |
| --- | --- | --- | --- | --- |
| 云·星穹铁道（国服） | `com.miHoYo.cloudgames.hkrpg` | Catalyst 平台身份修复、标题栏避让 | [源码](games/cloud-star-rail/) | [v1.0.0 下载页](https://github.com/MainasuK/PlayCover-UserPlugins/releases/tag/v1.0.0) — `CloudStarRail.dylib` |
| 云·原神（国服） | `com.miHoYo.cloudgames.ys` | 启动参数适配、标题栏避让、触摸断言闪退修复 | [源码](games/cloud-genshin-impact-cn/) | [v1.0.0 下载页](https://github.com/MainasuK/PlayCover-UserPlugins/releases/tag/v1.0.0) — `CloudGenshinImpactCN.dylib` |
| 云·原神（外服） | `com.hoyoverse.cloudgames.GenshinImpact` | 启动参数适配、标题栏避让、触摸断言闪退修复、视频灰屏修复 | [源码](games/cloud-genshin-impact/) | [v1.0.0 下载页](https://github.com/MainasuK/PlayCover-UserPlugins/releases/tag/v1.0.0) — `CloudGenshinImpact.dylib` |

## 安装

需要 Apple Silicon Mac，以及支持用户插件加载的 PlayTools。

1. 从表格中的下载页下载对应的 `.dylib`。
2. 完全退出游戏。
3. 在 PlayCover 中打开游戏的 **设置 → 杂项 → 自定义插件 → 添加**，选择文件。部分版本的按钮可能显示为 `settings.customPlugins.add`。
4. 重新启动游戏。

更新时，先退出游戏，再覆盖原路径的插件。如果所用 PlayCover 版本会将插件复制到托管目录，需要替换该副本或重新添加新版文件。移除时，在同一设置面板中删除插件条目并重启游戏。

用户插件会在游戏进程内执行代码，请确认源码和来源可信。

## 工作方式与验证范围

- **平台身份** — 仅在匹配的 Mac Catalyst 应用中，将当前 `NSProcessInfo` 实例所属具体类的 `isiOSAppOnMac` 返回值设为 `NO`。
- **标题栏避让** — 窗口激活时清除 AppKit 的 `fullSizeContentView` 标记，让游戏内容位于标题栏下方。
- **云原神触摸兼容** — 忽略空触摸集合，启用 SDK 已有的 `allowMismatch` 路径，处理 Catalyst 下可能触发断言的不匹配触摸事件。
- **外服云原神画面** — 使用标准 BT.709 视频范围 NV12 转换替换直接渲染的 Metal 管线，已在测试的 Apple A18 Pro 上恢复灰屏画面。验证覆盖关闭超分辨率时的直接渲染路径。

用户已确认国服云原神与国服云星铁运行正常。云星铁 4.7.0 在 MacBook Neo 上配合 PlayCover 随附的 PlayTools 完成测试。外服云原神 7.2.0 已进入会话，颜色修复经过 LLDB 实时注入验证并获用户确认。集成颜色修复后的插件在重启时自动加载的效果仍待验证。其他客户端版本与设备尚未验证。

分辨率、画面比例和键鼠映射由 PlayCover 游戏设置管理。

## 构建

需要完整 Xcode 和 macOS SDK。

```sh
./games/cloud-star-rail/build.sh
./games/cloud-genshin-impact-cn/build.sh
./games/cloud-genshin-impact/build.sh
```

每个脚本在对应游戏的 `build/` 目录生成 arm64 Mac Catalyst `.dylib`，并执行临时签名。输出名称与插件表格一致，每次构建保持固定路径。

## 许可证与致谢

采用 [GNU AGPL v3](LICENSE)。平台身份修复从 PlayTools 的云星铁补丁提取。感谢 [PlayCover](https://github.com/PlayCover/PlayCover) 和 [PlayTools](https://github.com/PlayCover/PlayTools) 项目。
