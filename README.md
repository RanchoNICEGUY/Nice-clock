# Nice Clock

144 个小表盘拼成一座 macOS 桌面时钟。每秒钟，变化的指针会转向新位置，画出时、分、秒。开启系统的「减弱动态效果」后，指针直接到位。

![Nice Clock 的白色表盘，显示 20 时 08 分 56 秒](docs/clock-face.svg)

这张图由程序在指定时刻导出，使用和 SwiftUI 画布相同的布局和指针坐标。

## 在本机运行

需要 macOS 13 或更新版本，以及带有 macOS SDK 的 Swift 5.9 或更新版本。项目没有外部 Swift 包依赖。

```bash
git clone https://github.com/RanchoNICEGUY/Nice-clock.git
cd Nice-clock
swift run ClockApp
```

在表盘空白处拖动窗口。将指针移入窗口，右上角会显示置顶、切换主题、设置、最小化和关闭。设置中可以切换 12 或 24 小时制，选择六种主题之一，或将过渡时长调整到 0.2 至 1.2 秒。最小化后时钟暂停刷新，恢复时直接对齐本地时间。

## 导出指定时刻

以下命令不会打开窗口。输入固定使用 24 小时制，输出为白色主题的 SVG。可用 `--12h` 改变显示方式。

```bash
swift run ClockApp --preview 20:08:56 > preview.svg
swift run ClockApp --preview 13:04:09 --12h | sed -n '2p'
```

`24:00:00` 等无效输入会返回状态码 64。预览命令写入标准输出，重定向前请确认目标文件可以覆盖。

## 验证与本地打包

```bash
./verify.sh
./build_clock.sh
open ClockApp.app
```

`verify.sh` 执行 XCTest，离屏绘制六种主题，并将命令行输出与本页的图逐字节比对。也可以单独执行 `swift test`。

`build_clock.sh` 将应用放在仓库根目录。如果同名文件、应用包或链接已经存在，脚本会保留它并返回 73。请先自行移动旧包再重建。脚本会剥离包内可执行文件的调试符号并检查本机构建路径。新包仅使用本机临时签名，未进行 Developer ID 签名或公证。

## 指针怎样组成数字

每个数字使用 4 列、6 行表盘。两根指针按同一个刻度值旋转，一根每 60 个刻度转一圈，另一根每 720 个刻度转一圈。每秒切换目标值，过渡期间用指数曲线插值。指针静止时，时钟等到下一秒再刷新。

原项目将 Desmos 的 *Clock in a Clock* 公式归功于 **elN4ch0 和 Arglin**。本项目沿用原仓库的 [GNU GPL v3 许可证](LICENSE)。参阅[来源与鸣谢](THIRD_PARTY_NOTICES.md)和[更新记录](CHANGELOG.md)。
