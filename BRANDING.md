# RemoteDesk macOS 二开说明

当前基线：RustDesk 1.5.3，工作分支 `custom/macos`。

## 占位品牌

| 项目 | 值 |
| --- | --- |
| 显示名 | RemoteDesk |
| Bundle ID | `com.example.remotedesk` |
| URL Scheme | `remotedesk` |
| macOS 组织标识 | `com.example` |
| 应用图标 | `res/mac-icon.png` / `flutter/macos/Runner/AppIcon.icns` |

正式发布前应把 `com.example.remotedesk` 替换成自有域名下的 Bundle ID，并替换图标。

## 已清理的 macOS 应用层指纹

- App 名称、窗口标题、菜单、关于页、Dock/程序坞名称
- Bundle ID、URL Scheme、Xcode Product Name、开发团队 ID
- 配置目录、日志目录、IPC 套接字、LaunchAgent/LaunchDaemon 标签
- macOS 安装/卸载/更新 AppleScript 中的可见名称和路径
- App 图标、托盘图标、应用内图标资源
- 关于页的 RustDesk 官网/隐私链接（自定义客户端下隐藏）
- “Powered by RustDesk” 展示
- 更新临时目录、更新锁、更新线程名等内部标识

## 保留项

- 默认 RustDesk 公共服务器、端口和公钥未改动，否则在没有自建服务器时会失去连接能力。
- 更新签名校验、TLS 校验等安全逻辑未改动。
- AGPL-3.0 许可证、源码版权声明和必要的上游归属信息保留。对外分发二进制时需要同时履行 AGPL 源码提供义务。
- `liblibrustdesk.dylib`、`rustdesk_core_main` 等 ABI 名称保留，避免破坏 Flutter/Rust 桥接；它们不出现在普通 UI 中。

## 构建

需要 Xcode、Rust 1.81、Flutter 3.44.9（Apple Silicon）以及 vcpkg 依赖。官方 CI 基线可参考 `.github/workflows/flutter-build.yml` 的 `build-for-macOS` 任务。

```bash
python3 build.py --flutter --hwcodec --unix-file-copy-paste --screencapturekit
```

生成的 App 位于：

```text
flutter/build/macos/Build/Products/Release/RemoteDesk.app
```

## GitHub Actions

仓库带有 `.github/workflows/build-remotedesk-macos.yml`，可在 GitHub 的 macOS runner 上生成未签名 `.app`、`.zip` 和 `.dmg`。工作流通过 `patches/hbb_common-remotedesk.patch` 在 CI 中应用子模块的两行品牌改动，因此不需要单独发布 `hbb_common` 仓库。

## 已产出安装包

GitHub Actions（`build-remotedesk-macos.yml`）已在 macOS 26 arm64 runner 上完成构建：

- 运行记录：https://github.com/hypnoticqwe/remotedesk-macos/actions/runs/47051498205
- 发布页：https://github.com/hypnoticqwe/remotedesk-macos/releases/tag/v1.5.3-remotedesk
- 本地文件：`dist/RemoteDesk-1.5.3-macos-arm64.dmg`

校验信息：

- Bundle ID：`com.example.remotedesk`
- 版本：`1.5.3`，最低系统要求 macOS 12.3
- 签名：ad-hoc（未做 Developer ID 签名与公证）

首次打开被 macOS 拦截时，右键选择“打开”，或执行：

```bash
xattr -dr com.apple.quarantine /Applications/RemoteDesk.app
```

## 重新构建

```bash
gh workflow run build-remotedesk-macos.yml -R hypnoticqwe/remotedesk-macos --ref custom/macos
gh workflow run publish-remotedesk-release.yml -R hypnoticqwe/remotedesk-macos \
  --ref custom/macos -f run-id=<构建运行ID> -f tag=v1.5.3-remotedesk
```
