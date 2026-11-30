# PlayCover User Plugins

[English](README.md) | [简体中文](README_CN.md)

Game-specific user plugins for PlayCover / PlayTools. Each plugin builds into a standalone `.dylib` and loads through the corresponding game's custom plugin settings.

## Plugins

| Game | Bundle ID | Features | Source | Download |
| --- | --- | --- | --- | --- |
| Honkai: Star Rail · Cloud (China) | `com.miHoYo.cloudgames.hkrpg` | Catalyst platform identity fix and title bar avoidance | [Source](games/cloud-star-rail/) | [v1.0.0 release](https://github.com/MainasuK/PlayCover-UserPlugins/releases/tag/v1.0.0) — `CloudStarRail.dylib` |
| Genshin Impact · Cloud (China) | `com.miHoYo.cloudgames.ys` | Launch parameter compatibility, title bar avoidance, and touch assertion fix | [Source](games/cloud-genshin-impact-cn/) | [v1.0.0 release](https://github.com/MainasuK/PlayCover-UserPlugins/releases/tag/v1.0.0) — `CloudGenshinImpactCN.dylib` |
| Genshin Impact · Cloud (Global) | `com.hoyoverse.cloudgames.GenshinImpact` | Launch parameter compatibility, title bar avoidance, touch assertion fix, and gray video correction | [Source](games/cloud-genshin-impact/) | [v1.0.0 release](https://github.com/MainasuK/PlayCover-UserPlugins/releases/tag/v1.0.0) — `CloudGenshinImpact.dylib` |

## Installation

Requires an Apple Silicon Mac and a PlayTools version that supports user plugins.

1. Download the matching `.dylib` from the release page in the table.
2. Fully quit the game.
3. In PlayCover, open the game's **Settings → Miscellaneous → Custom Plugins → Add**, then select the file. Some versions display `settings.customPlugins.add` as the button label.
4. Launch the game.

To update, quit the game and replace the plugin at its existing path. If your PlayCover version copies plugins into a managed directory, replace that copy or add the updated file again. To remove a plugin, delete its entry from the same settings panel and restart the game.

Plugins execute code inside the game process. Review their source and origin before loading them.

## Behavior and validation

- **Platform identity** — Only in the matching Mac Catalyst app, override `isiOSAppOnMac` on the concrete class of the current `NSProcessInfo` instance to return `NO`.
- **Title bar avoidance** — Clear AppKit's `fullSizeContentView` window style when a window becomes key, keeping game content below the title bar.
- **Genshin touch compatibility** — Ignore empty touch collections and use the SDK's existing `allowMismatch` path to handle unmatched Catalyst touch events that otherwise trigger an assertion.
- **Global Genshin video** — Replace the direct Metal rendering pipeline with standard BT.709 video-range NV12 conversion. This restored gray video on the tested Apple A18 Pro. Validation covers the direct rendering path with super resolution disabled.

China Genshin and China Star Rail were confirmed working by the user. Star Rail 4.7.0 was tested on a MacBook Neo with PlayCover's bundled PlayTools. Global Genshin 7.2.0 entered a session, and its color correction was confirmed through a live LLDB injection and by the user. Automatic loading of the integrated color correction after a restart remains unverified. Other client versions and devices remain unverified.

Resolution, aspect ratio, and key mappings are managed through PlayCover's game settings.

## Build

Requires full Xcode with the macOS SDK.

```sh
./games/cloud-star-rail/build.sh
./games/cloud-genshin-impact-cn/build.sh
./games/cloud-genshin-impact/build.sh
```

Each script writes its arm64 Mac Catalyst `.dylib` to the game's `build/` directory and applies an ad hoc signature. Output names match the download table and remain stable between builds.

## License and credits

Licensed under [GNU AGPL v3](LICENSE). The platform identity fix was extracted from the Cloud Star Rail patch in PlayTools. Thanks to [PlayCover](https://github.com/PlayCover/PlayCover) and [PlayTools](https://github.com/PlayCover/PlayTools).
