#!/bin/bash
# 在仓库根目录生成本地应用包。遇到旧包、同名文件或链接时，保留原对象并退出。
set -euo pipefail

if (( $# )); then
    printf '%s\n' '用法：./build_clock.sh' >&2
    exit 64
fi

cd -- "$(dirname -- "$0")"
root="$(pwd -P)"
app="$root/ClockApp.app"
if [[ -e "$app" || -L "$app" || -L "$root/.build" ]]; then
    printf '%s\n' '目标已存在，或构建目录是符号链接。请检查目录，原文件将保留。' >&2
    exit 73
fi

swift build -c release --product ClockApp
bin="$(swift build -c release --show-bin-path)/ClockApp"
[[ -x "$bin" ]] || { printf '%s\n' '未找到可执行文件。' >&2; exit 1; }

# mkdir 独占新目录，避免覆盖编译过程中出现的同名包。
mkdir "$app" || exit 73
mkdir "$app/Contents" "$app/Contents/MacOS"
# 只剥离新包的调试符号，保留 SwiftPM 构建目录中的原始产物。
executable="$app/Contents/MacOS/ClockApp"
/usr/bin/strip -S -o "$executable" "$bin"
if LC_ALL=C /usr/bin/grep -aFq -e "$root/" -e '/Users/' -e '/var/folders/' "$executable"; then
    printf '%s\n' '应用包仍带有本机构建路径，已停止打包。' >&2
    exit 1
else
    [[ $? -eq 1 ]] || exit 1
fi
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>ClockApp</string>
    <key>CFBundleIdentifier</key>
    <string>io.github.ranchoniceguy.NiceClock</string>
    <key>CFBundleName</key>
    <string>ClockApp</string>
    <key>CFBundleDisplayName</key>
    <string>Nice Clock</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.1.0</string>
    <key>CFBundleVersion</key>
    <string>2</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST
/usr/bin/plutil -lint "$app/Contents/Info.plist"
# 仅对刚刚创建的包做本地临时签名，无证书、无时间戳请求。
/usr/bin/codesign --sign - --timestamp=none "$app"
/usr/bin/codesign --verify --strict "$app"
printf '%s\n' '已完成本地构建。用 open ClockApp.app 打开时钟。'
