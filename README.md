# Nice Clock (Clock of Clocks) ⏰

<p align="center">
<img width="800" height="319" alt="CleanShot 2026-08-22 at 3  32 55" src="https://github.com/user-attachments/assets/a89221ad-3ec6-4f3e-9c3f-29f9b1986dff" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Platform-macOS%2013.0+-blue?style=flat-square&logo=apple" alt="macOS" />
  <img src="https://img.shields.io/badge/Swift-5.9+-orange?style=flat-square&logo=swift" alt="Swift" />
  <img src="https://img.shields.io/badge/License-GPL--3.0-green?style=flat-square" alt="License" />
</p>

[English](#english) | [中文说明](#chinese)

---

<a name="english"></a>
## 🇬🇧 English

**Nice Clock** is a sleek, frameless, and minimalist kinetic desktop clock for macOS. It reproduces the iconic **"Clock in a Clock" (Clock of Clocks)** mathematical formulation originally created on Desmos by **elN4ch0** and **Arglin**.

Instead of traditional digital numbers, time is formed by **144 synchronized miniature analog clocks** whose minute and hour hands rotate continuously to trace out the digits of current time ($HH:MM:SS$).

---

### ✨ Features

- 🪟 **Frameless & Borderless**: Completely removed standard macOS window title bars and sidebars (`NSWindowStyleMask.borderless`).
- 🖱️ **Free Dragging**: Click and drag anywhere on the clock to move the window freely around your desktop.
- 🎛️ **Auto-Hiding Floating Micro-Controls**: Subtle floating buttons appear when hovering over the window and fade out smoothly when idle:
  - 🔴 **Close** ($\times$)
  - 🟡 **Minimize** ($-$)
  - 📌 **Always on Top** (Pin window above all apps)
  - 🎨 **Theme Switcher** (Cycle through built-in color schemes)
  - ⚙️ **Settings Drawer** (Toggle 12h/24h format & fine-tune transition speed)
- 🎨 **6 Aesthetic Themes**:
  - **Desmos White**: Crisp minimalist black lines on clean white background.
  - **OLED Dark**: Pitch-black background with pure white hand geometry.
  - **Frosted Glass**: Translucent glassmorphism with subtle glow.
  - **Cyberpunk**: Vibrant neon cyan and hot pink accents.
  - **Matrix Green**: Terminal phosphor-green aesthetic.
  - **Luxury Gold**: Warm champagne gold tones.
- ⚡ **High Performance Native Swift**: 60 / 120 FPS smooth rendering powered by SwiftUI `Canvas` and AppKit.

---

### 📐 Mathematical Mechanics

The application directly executes the single-line Desmos formula:

$$v(t) = v_{\text{start}} + (v_{\text{target}} - v_{\text{start}}) \cdot \frac{1 - e^{-10t}}{1 - e^{-10}}$$

- **Grid Layout**: 6 digits ($HH:MM:SS$) $\times$ 24 clocks per digit (4 columns $\times$ 6 rows) = **144 small analog clocks**.
- **Hand Angles**:
  - **Minute Hand** (length $1.0$): $\theta_{\text{min}} = v \cdot \frac{2\pi}{60}$
  - **Hour Hand** (length $0.8$): $\theta_{\text{hr}} = v \cdot \frac{2\pi}{720}$
- **Kinetic Easing**: Smooth physical acceleration and deceleration curve $\frac{1 - e^{-10t}}{1 - e^{-10}}$ provides fluid kinetic hand choreography during digit transitions.

---

### 🚀 Build & Run

#### Prerequisites
- macOS 13.0 (Ventura) or later
- Xcode / Swift 5.9+ command line tools

#### Building the Application

```bash
# Clone the repository
git clone https://github.com/langcher752-droid/Nice-clock.git
cd Nice-clock

# Build release .app bundle
chmod +x build_clock.sh
./build_clock.sh

# Launch the app
open ClockApp.app
```

Or run directly via Swift Package Manager:
```bash
swift run ClockApp
```

---

<a name="chinese"></a>
## 🇨🇳 中文说明

**Nice Clock** 是一款专为 macOS 设计的极简、无边框动力学数字时钟软件。它精准还原了 **elN4ch0** 与 **Arglin** 在 Desmos 平台上创作的经典数学艺术作品 —— **“时钟里的时钟”（Clock in a Clock / Clock of Clocks）**。

整座时钟由 **144 个微型模拟时钟**组成，所有表盘的时针与分针按照精确的数学矩阵与动力学插值算法协同转动，实时构成当前的数字时间（$HH:MM:SS$）。

---

### ✨ 主要特性

- 🪟 **无 Bar、无边栏设计**：完全移除系统窗口标题栏与侧边栏，呈现纯粹的极简视觉效果。
- 🖱️ **桌面自由拖拽**：按住表盘任意位置即可在桌面随心拖拽放置。
- 🎛️ **悬浮微型按钮**：鼠标悬停时平滑浮现微型控制按钮，无操作时自动渐隐：
  - 🔴 **关闭应用** ($\times$)
  - 🟡 **窗口最小化** ($-$)
  - 📌 **置顶显示**（窗口保持在所有软件最上层）
  - 🎨 **主题切换**（快速切换多种配色风格）
  - ⚙️ **设置面板**（支持 12/24 小时制切换及过渡动画速度调节）
- 🎨 **6 种色彩主题**：
  - **Desmos 经典白**：白底黑线，还原经典纯粹的数学线稿质感。
  - **OLED 纯黑**：深邃黑底搭配纯白几何指针。
  - **磨砂毛玻璃**：半透明毛玻璃背景与柔和光感。
  - **赛博朋克**：电光霓虹蓝与粉紫荧光。
  - **黑客帝国**：暗绿荧光终端风格。
  - **奢华金**：沉稳典雅的香槟金配色。
- ⚡ **原生极致性能**：基于 Swift 6 与 SwiftUI `Canvas` / AppKit，60 / 120 FPS 高刷流畅运行。

---

### 📐 数学原理与动力学公式

本软件严格解析并实现了 Desmos 单行时钟公式：

$$v(t) = v_{\text{start}} + (v_{\text{target}} - v_{\text{start}}) \cdot \frac{1 - e^{-10t}}{1 - e^{-10}}$$

- **网格构成**：6 个时间数字（时、分、秒）$\times$ 每个数字 24 个表盘（4 列 $\times$ 6 行）= **共 144 个模拟时钟**。
- **指针角度计算**：
  - **分针**（长度 $1.0$）：$\theta_{\text{min}} = v \cdot \frac{2\pi}{60}$
  - **时针**（长度 $0.8$）：$\theta_{\text{hr}} = v \cdot \frac{2\pi}{720}$
- **指数动力学平滑**：利用 $\frac{1 - e^{-10t}}{1 - e^{-10}}$ 曲线赋予指针在数字翻转时先快后慢的真实机械阻尼质感。

---

### 🚀 编译与运行

#### 环境要求
- macOS 13.0 (Ventura) 及以上
- Swift 5.9+ / Xcode 命令行工具

#### 一键编译与启动

```bash
# 克隆仓库
git clone https://github.com/langcher752-droid/Nice-clock.git
cd Nice-clock

# 构建 macOS 原生应用程序包
chmod +x build_clock.sh
./build_clock.sh

# 启动时钟
open ClockApp.app
```

或使用 Swift 命令行直接运行：
```bash
swift run ClockApp
```

---

### 📜 鸣谢与开源协议 (Credits & License)

- **Original Desmos Formula**: elN4ch0 & Arglin
- **License**: [GNU General Public License v3.0](LICENSE)

---

## 推荐

如果你在找 OpenAI 兼容的大模型 API 中转 / 聚合服务，可以试试 [vsllm.cc](https://vsllm.cc/register?aff=K1Pe)（推荐链接）。
