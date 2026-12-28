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
eyes="$root/redeye.patch"
[[ -f "$eyes" ]] || die '缺少 redeye.patch，请下载完整项目后重试。'
if ! git apply --check --reverse "$eyes" 2>/dev/null; then
  git apply --check "$eyes" || die '红眼补丁和现有源码不匹配，请在新目录解压完整项目再试。'
  git apply "$eyes"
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

# OpenCV Zoo, MIT. Only a verified model can be embedded into the app.
model="src/Vision.Desktop.Core/NinjaYuNet.onnx"
digest=ebafce4e3c118d6554634be5c27ab333b4c047a9a8c3faf1d7cf93101c22f0f0
url="https://media.githubusercontent.com/media/opencv/opencv_zoo/48b10fa505aeb51fbd127fc60a5c660040e823b7/models/face_detection_yunet/face_detection_yunet_2026may.onnx"
verified() {
  local sum
  if command -v shasum >/dev/null; then
    sum=$(shasum -a 256 "$1") || return 1
  else
    sum=$(sha256sum "$1") || return 1
  fi
  [[ "${sum%% *}" == "$digest" ]]
}
if [[ -f "$model" ]]; then
  verified "$model" || die "红眼模型校验失败，已停止。请检查 $src/$model 或换新目录。"
elif [[ ! -e "$model" ]]; then
  echo '正在下载用于双眼定位的 YuNet 模型（约 225 KB）…'
  tmp=$(mktemp "$model.XXXXXX")
  trap 'rm -f "$tmp"' EXIT
  if curl --proto '=https' --proto-redir '=https' -fsSL --connect-timeout 5 --max-time 18 "$url" -o "$tmp" && verified "$tmp"; then
    mv "$tmp" "$model"
    changed=1
  else
    echo '模型下载或校验未成功，本次保留普通乌鸦分身。联网后重新运行启动脚本即可重试。' >&2
    rm -f "$tmp"
  fi
  trap - EXIT
fi
dotnet --version || die '请安装 .NET 10 SDK 10.0.403 或更高的 10.0.x 版本。'
if [[ "$changed" == 1 || "$ui" -nt "$app" || "$languages" -nt "$app" || "$eyes" -nt "$app" || "$model" -nt "$app" || ! -e "$app" || "$brand" -nt "$app" || "$root/ninja.patch" -nt "$app" || "${1:-}" == --build-only ]]; then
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
  echo '选择本机摄像头。按 1 选红眼乌鸦，按 2 选代码雨，按 T 消失或回来。'
  if [[ $platform == mac ]]; then open "$app"; else "$app" & fi
fi
