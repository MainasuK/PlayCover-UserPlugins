# PlayCover User Plugins

供 PlayCover / PlayTools 加载的游戏用户插件，源码按游戏放在 `games/` 下。每个插件独立构建为 `.dylib`，通过对应游戏的设置添加。

## 插件目录

| 游戏 | 源码 | 适用 Bundle ID | 功能 |
| --- | --- | --- | --- |
| 云·星穹铁道（国服） | [cloud-star-rail](games/cloud-star-rail/) | `com.miHoYo.cloudgames.hkrpg` | 保留 Catalyst 平台身份，修复特定环境下启动请求被拒绝的问题；让游戏内容避让窗口标题栏。 |

### 云·星穹铁道

- **平台身份修复**：仅在目标应用以 Mac Catalyst 运行时，将当前 `NSProcessInfo` 实例所属类的 `isiOSAppOnMac` 返回值设为 `NO`，避免云游戏客户端误选平台类型。
- **标题栏避让**：窗口激活时，取消 AppKit 的 `fullSizeContentView` 标记，让标题栏与游戏内容分开布局。此插件适用于希望保留标题栏的窗口模式。
- **分辨率**：插件不读写 PlayCover 的分辨率配置。分辨率、画面比例和键鼠映射仍由 PlayCover 游戏设置管理。
- **验证范围**：在 MacBook Neo 上，配合 PlayCover 随附的 PlayTools 与云·星穹铁道 4.7.0 完成了启动和标题栏布局测试；未验证其他客户端版本。

## 构建与安装

需要 Apple Silicon Mac 和完整 Xcode（含 macOS SDK）。

```sh
./games/cloud-star-rail/build.sh
```

输出：`games/cloud-star-rail/build/CloudStarRail.dylib`（arm64，Mac Catalyst，临时签名）。

1. 完全退出游戏。
2. 在 PlayCover 中打开该游戏的设置 → **杂项** → **自定义插件** → **添加**，选择构建出的 `.dylib`。部分版本的按钮可能显示为 `settings.customPlugins.add`。
3. 重新启动游戏。

需要支持用户插件加载的 PlayTools。继续使用 PlayCover 随附的 PlayTools 即可，无需替换为本仓库的定制版本。若之前手动注入过其他 PlayTools，请先清理重复引用，避免同时加载多份。

移除时，在同一设置区域删除插件并重启游戏。用户插件会在游戏进程内执行代码，请确认源码和来源可信。

## 目录约定

```text
games/
  cloud-star-rail/
    CloudStarRail.m
    build.sh
```

新增插件使用独立的游戏目录，并在上方目录表中补充适用 Bundle ID、功能和验证范围。

## 许可证与致谢

采用 [GNU AGPL v3](LICENSE)。平台身份修复从 PlayTools 中的云星铁补丁提取；感谢 [PlayCover](https://github.com/PlayCover/PlayCover) 和 [PlayTools](https://github.com/PlayCover/PlayTools) 项目。
