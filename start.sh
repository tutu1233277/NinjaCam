#!/usr/bin/env bash
# NinjaCam • 2026-12-26 • GPL-3.0
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
pin=1c4faacedbb695b5120502fa965aff3370587444
src="$root/.ninjacam/Vision"
die() { echo "$*" >&2; exit 1; }
case "$(uname -s)" in
  Darwin)
    [[ "$(uname -m)" == arm64 ]] || die 'Mac 仅支持 Apple 芯片，请直接使用原生终端。'
    [[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 14 ]] || die '需要 macOS 14 或更新版本。'
    xcode-select -p >/dev/null || die '请先安装 Xcode Command Line Tools。'
    app="$src/artifacts/mac/NinjaCam.app"
    platform=mac ;;
  MINGW*|MSYS*) platform=win; app="$src/artifacts/NinjaCam/Vision.exe" ;;
  *) die '请在 Apple 芯片 Mac 的终端或 Windows x64 的 Git Bash 里运行。' ;;
esac
command -v git >/dev/null || die '请先安装 Git。'
command -v dotnet >/dev/null || die '请先安装 .NET 10 SDK（10.0.403 或更高的 10.0.x 版本）。'
if [[ ! -d "$src/.git" ]]; then
  [[ ! -e "$src" ]] || die "已有同名目录，保留原文件。请换到新目录重试。"
  mkdir -p "$root/.ninjacam"
  echo '正在获取 Vision v3.1.0 源码和模型…'
  git -c core.autocrlf=false clone --depth 1 --branch v3.1.0 https://github.com/adamosmanski/Vision.git "$src"
fi
cd "$src"
[[ "$(git rev-parse HEAD)" == "$pin" ]] || die '上游版本不符，已停止。请检查 v3.1.0。'
room="$root/auto-room.patch"
[[ -f "$room" ]] || die '缺少 auto-room.patch，请解压整个项目后重试。'
sharp="$root/sharp-room.patch"
[[ -f "$sharp" ]] || die '缺少 sharp-room.patch，请下载完整项目后再启动。'
changed=0
if git apply --check --reverse "$sharp" 2>/dev/null; then
  echo '清晰空景补丁已经就绪。'
else
  if git apply --check --reverse "$room" 2>/dev/null; then
    echo '自动实景补丁已经就绪。'
  else
    if ! git apply --check --reverse "$root/ninja.patch" 2>/dev/null; then
      git apply --check "$root/ninja.patch" || die '基础补丁不匹配。请在全新目录重试。'
      git apply "$root/ninja.patch"
    fi
    git apply --check "$room" || die '自动实景补丁不匹配。请在全新目录重试。'
    git apply "$room"
    changed=1
  fi
  git apply --check "$sharp" || die '清晰空景补丁不匹配，请在新目录解压完整版。'
  git apply "$sharp"
  changed=1
fi
dotnet --version || die '请安装 .NET 10 SDK 10.0.403 或更高的 10.0.x 版本。'
if [[ "$changed" == 1 || "$sharp" -nt "$app" || ! -e "$app" || "$room" -nt "$app" || "$root/ninja.patch" -nt "$app" || "${1:-}" == --build-only ]]; then
  echo '正在本机构建 NinjaCam。首次运行需要从 NuGet 下载依赖。'
  if [[ $platform == mac ]]; then
    bash installer/macos/build-app.sh
    if [[ -e "$app" ]]; then
      mv "$app" "$app.$(date +%s).bak"
    fi
    mv artifacts/mac/Vision.app "$app"
  else
    dotnet publish src/Vision.Desktop.Windows -c Release -r win-x64 --self-contained true -o artifacts/NinjaCam
  fi
fi
echo "应用位置 $app"
if [[ "${1:-}" != --build-only ]]; then
  echo '选本机摄像头和「自动实景」。先离开画面，看到「已记住空景」后回来。按 1 选乌鸦，按 2 选代码雨，按 T 消失或回来。'
  if [[ $platform == mac ]]; then open "$app"; else "$app" & fi
fi
