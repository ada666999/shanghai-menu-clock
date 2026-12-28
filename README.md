# Shanghai Menu Clock · 上海时间

在 macOS 菜单栏显示上海日期和时间，保持系统时区不变。
菜单栏显示示例为 `11月4日 周三 14:10`。支持多显示器，采用 [MIT 许可证](LICENSE)。

## 安装和开关

1. 从 [GitHub Releases](https://github.com/ada666999/shanghai-menu-clock/releases/latest) 下载 [Apple Silicon 安装包](https://github.com/ada666999/shanghai-menu-clock/releases/download/v1.0.1/Shanghai-Menu-Clock-v1.0.1-macOS-arm64.zip)（macOS 13 及以上）。
2. 解压，将 `上海时间.app` 放进“应用程序”。更新前先正常关闭旧版本。
3. 从启动台搜索“上海时间”并打开。
4. 点击右上角的上海时间，选择“关闭上海时间，恢复原时钟”即可退出；控制窗口中也有同名按钮。

关闭控制窗口本身不会关闭菜单栏时钟。运行中可从时钟菜单再次打开控制窗口。

时钟固定使用 `Asia/Shanghai`（UTC+8），以 24 小时制显示。

## 双屏与系统时钟

- 使用 macOS 原生菜单栏项目，在多屏菜单栏中显示同一上海时间。
- 菜单栏遵循系统的多显示器及全屏显示设置；隐藏时移到屏幕顶部查看。
- 运行期间把原生时钟缩为小模拟表盘，并隐藏原生日期和星期；正常退出后恢复启动前的这三项设置。
- macOS 15 的原生时钟无法通过受支持的设置关闭或移到上海时钟左侧。本应用不使用悬浮遮挡。
- 启停时会重启 Control Center 进程以刷新时钟显示，菜单栏图标可能短暂刷新。
- 若强制结束进程或意外断电，再打开并正常关闭本应用即可恢复原时钟样式。运行期间手动修改的这三项时钟设置也会在退出时恢复为启动前的值。

## 环境与限制

- 安装包架构：Apple Silicon / arm64。
- 最低部署目标为 macOS 13。v1.0.0 实测环境为 macOS 15.7.7、Apple M1 Max。
- 本机 ad-hoc 签名，未使用 Apple Developer ID 签名或公证；从 GitHub 下载后可能受到 Gatekeeper 检查。仅对自己构建并验证的安装包使用系统“隐私与安全性”里的打开选项。
- 无网络访问、遥测、自动更新、开机自启或后台守护程序。
- 可将同一版本的 ZIP 和 `SHA256SUMS.txt` 下载到同一目录，在该目录运行 `shasum -a 256 -c SHA256SUMS.txt` 校验文件。

## 从源码构建

需要 Apple Silicon Mac、Xcode Command Line Tools（clang、SDK）和 Python 3，无第三方依赖。

```sh
./build.sh
./package.sh
```

`build.sh` 编译 AppKit 应用、生成图标、本地签名并运行测试。
输出为 `build/上海时间.app`。`package.sh` 重新构建后生成安装包与 SHA-256 校验文件，放在 `dist/`。
构建和测试不会启动应用或修改系统时钟设置。

## 文件

| 文件 | 用途 |
| --- | --- |
| `main.m` | 菜单栏时钟、控制窗口、原生时钟设置保存与恢复 |
| `Info.plist` | 应用信息；Bundle ID 为 `local.ada.shanghai-clock` |
| `icon.m` | 应用图标生成器 |
| `test_time.py` | 固定时刻的时区、跨午夜、跨年、美国夏令时切换测试 |
| `build.sh` / `package.sh` | 构建、验证及打包 |

## v1.0.0 验证记录

- 16 项固定日期/时区测试通过。
- 应用签名和 Info.plist 验证通过。
- 原安装的退出按钮已验证可恢复原有时钟设置，系统时区保持不变。
- 用户已确认 Studio Display 与 MacBook 内置屏幕均显示正确。
- 原安装已确认被启动台收录。

## 卸载

先正常关闭上海时间，再将“应用程序”中的应用移入废纸篓。

## 许可证

自 v1.0.1 起采用 [MIT 许可证](LICENSE)。Copyright (c) 2026 ada666999.
