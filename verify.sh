#!/bin/bash
# 离线验证公开说明、SwiftUI 画面和命令行入口。不会启动桌面窗口。
set -euo pipefail
cd -- "$(dirname -- "$0")"
bash -n build_clock.sh
swift test
swift run ClockApp --preview 20:08:56 | cmp - docs/clock-face.svg
bin="$(swift build --show-bin-path)/ClockApp"
"$bin" --preview 00:00:00 --12h | grep -F '上午 12:00:00' >/dev/null
if "$bin" --preview 24:00:00 >/dev/null 2>&1; then
    printf '%s\n' '非法时间未被拒绝。' >&2
    exit 1
else
    status=$?
    [[ "$status" -eq 64 ]] || exit "$status"
fi
printf '%s\n' '单元测试、预览一致性和边界输入验证通过。'
