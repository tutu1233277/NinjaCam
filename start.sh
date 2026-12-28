#!/usr/bin/env bash
# NinjaCam • 2026-12-29 • GPL-3.0
set -euo pipefail
cd "$(dirname "$0")"
root="$PWD"
pin=1c4faacedbb695b5120502fa965aff3370587444
src="$root/.ninjacam/Vision"
# Keep a previously built, watermarked checkout and any local edits intact.
if [[ -f "$src/src/Vision.Desktop.Core/Video/NinjaCamWatermark.cs" ]]; then
  src="$root/.ninjacam/Vision-ui"
fi
# Build the original crow animation in a clean checkout on upgrade.
# Leave the previous build and any local edits untouched.
if [[ -f "$src/src/Vision.Desktop.Core/Effects/Teleport/Styles/CrowEyeFlare.cs" ]]; then
  src="$root/.ninjacam/Vision-crows"
fi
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
  old="$root/.ninjacam/Vision"
  if [[ "$src" != "$old" && -d "$old/.git" && "$(git -C "$old" rev-parse HEAD)" == "$pin" ]]; then
    git -c core.autocrlf=false clone --no-local --depth 1 --branch v3.1.0 "$old" "$src"
  else
    echo '正在获取 Vision v3.1.0 源码和模型…'
    git -c core.autocrlf=false clone --depth 1 --branch v3.1.0 https://github.com/adamosmanski/Vision.git "$src"
  fi
fi
cd "$src"
[[ "$(git rev-parse HEAD)" == "$pin" ]] || die '上游版本不符，已停止。请检查 v3.1.0。'
brand="$root/creator.patch"
[[ -f "$brand" ]] || die '缺少 creator.patch，请下载完整项目后重试。'
ui="$root/cartoon.patch"
[[ -f "$ui" ]] || die '缺少 cartoon.patch，请下载完整项目后重试。'
changed=0
# The new header replaces some of the old branding patch's lines.
if git apply --check --reverse "$ui" 2>/dev/null; then
  echo 'NinjaCam 卡通界面已就绪。'
elif git apply --check --reverse "$brand" 2>/dev/null; then
  echo 'NinjaCam 图图版已就绪。'
else
  if git apply --check --reverse "$root/ninja.patch" 2>/dev/null; then
    echo '双特效补丁已经就绪。'
  else
    git apply --check "$root/ninja.patch" || die '补丁不匹配。请在全新目录重试。'
    git apply "$root/ninja.patch"
  fi
  git apply --check "$brand" || die '署名补丁与现有源码不匹配，请在新目录解压完整项目后再试。'
  git apply "$brand"
  changed=1
fi
languages="$root/languages.patch"
[[ -f "$languages" ]] || die '缺少 languages.patch，请下载完整项目后重试。'
if ! git apply --check --reverse "$languages" 2>/dev/null; then
  git apply --check "$languages" || die '语言补丁与本地源码不匹配，请在新目录解压完整项目再试。'
  git apply "$languages"
  changed=1
fi

if ! git apply --check --reverse "$ui" 2>/dev/null; then
  git apply --check "$ui" || die '界面补丁和现有源码不匹配，请在新目录解压完整项目再试。'
  git apply "$ui"
  changed=1
fi

dotnet --version || die '请安装 .NET 10 SDK 10.0.403 或更高的 10.0.x 版本。'
if [[ "$changed" == 1 || "$ui" -nt "$app" || "$languages" -nt "$app" || ! -e "$app" || "$brand" -nt "$app" || "$root/ninja.patch" -nt "$app" || "${1:-}" == --build-only ]]; then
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
if [[ $platform == win && -d artifacts/NinjaCam ]]; then
  cp THIRD-PARTY-NOTICES.md artifacts/NinjaCam/THIRD-PARTY-NOTICES.md
fi
echo "应用位置 $app"
if [[ "${1:-}" != --build-only ]]; then
  echo '选择本机摄像头。按 1 选乌鸦分身，按 2 选代码雨，按 T 消失或回来。'
  if [[ $platform == mac ]]; then open "$app"; else "$app" & fi
fi
