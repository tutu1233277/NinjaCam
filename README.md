# NinjaCam · 会议消失术

NinjaCam 是一款会议特效工具。开启手势触发、选好剪刀手后，比个 ✌️ 就能从画面里消失，放下手再比一次就能回来。

按 **1** 选择红眼乌鸦分身，按 **2** 切换到绿色代码雨。也可以按 **T** 消失或回来。

**小红书：图图bigeartara** · [支持图图](SUPPORT.md)

「小红书：图图bigeartara」显示在 NinjaCam 窗口标题和设置区的应用名称旁。预览与虚拟摄像头输出不叠加水印。点击「设置」里的「支持图图」可以查看微信收款码，支持完全自愿。旧版用户请退出应用，在新版项目目录运行 `bash start.sh` 重新构建。

## 红眼乌鸦分身

选择图片背景，按 **1** 选乌鸦分身。在「特效」里打开「使用手势触发」，选择剪刀手，面向摄像头比 ✌️ 约半秒，手放在脸旁，别挡住眼睛。双眼先亮红光，约 0.7 秒后乌鸦飞散。放下手，等动画结束再比一次就能回来。也可以按 **T** 触发。

- 红光只在乌鸦分身消失时出现。回场和代码雨保持原效果。
- 首次构建会从 OpenCV Zoo 下载约 225 KB 的 [YuNet 眼部定位模型](https://github.com/opencv/opencv_zoo/tree/48b10fa505aeb51fbd127fc60a5c660040e823b7/models/face_detection_yunet)，校验通过后嵌入程序。识别在本机完成，无需上传视频。
- 启动脚本提示下载失败时，可先用普通乌鸦分身，联网后重跑 `bash start.sh`。如果没有红光，请保持正脸、光线充足，避免镜片反光和手部遮挡，再按 **T** 测试。未能定位双眼时会保留普通乌鸦效果。

## 先拍出第一条

1. 按下方步骤启动。点「视频源」，选择电脑摄像头，按系统提示允许访问。
2. 点击「背景」→「添加背景」，上传并选中一张喜欢的虚拟背景图片，也可以直接选用内置的黑色背景。**必须选中图片背景，才能触发消失特效。**
3. 点「特效」，选择乌鸦分身或代码雨消失。等人像轮廓稳定，点击主窗口，再按 **T**。等动画结束再按一次。
4. 想用手势，在「特效」打开「使用手势触发」，选择剪刀手、张开手掌或竖起拇指。保持约半秒后松开，再做一次即可回来。自定义结印动作可以配合按键拍摄。

| 快捷键 | 效果 |
| --- | --- |
| 主键盘 1 | 选中乌鸦分身，原名 Karasu Bunshin |
| 主键盘 2 | 选中代码雨消失，原名 Jack Out |
| T | 用选中的效果消失或回来 |

快捷键在应用窗口内使用。只想拍同款时，直接录预览窗口即可。摄像头画面里消失不会退出会议，麦克风也不会自动静音。

## 让豆包工作协助安装

把下面这段发给能访问你本机的助手。若助手只提供云端桌面，请在自己的电脑上完成下面的手动步骤。

> 帮我在本机运行 https://github.com/tutu1233277/NinjaCam 。先读 README 和 start.sh，检查系统、CPU、Git 和 .NET 10 SDK 版本。仅在新的项目文件夹内操作，按对应平台的说明构建。缺少依赖时告诉我官方安装方式。需要管理员权限、摄像头授权或更改系统设置时先停下来让我处理。不要关闭系统安全保护。完成后告诉我应用路径，并指导我测试乌鸦分身和代码雨消失。如果无法操作我的本机，请直接给我手动步骤。

## 自己安装

使用 Git 克隆仓库，或点 GitHub 右上方 **Code → Download ZIP** 并解压。打开终端进入含有 `start.sh` 的文件夹。首次构建需要联网访问 GitHub 和 NuGet，完成后启动器会复用本机构建结果。

### Mac · Apple 芯片，macOS 14 及以上

安装 [微软 .NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0) 的 macOS Arm64 版，选择 10.0.403 或更高的 10.0.x 版本。安装 Xcode 命令行工具，其中包含 Git。已有工具可略过。

```bash
xcode-select --install
```

安装完成后，在 NinjaCam 目录运行以下命令。也可以双击有执行权限的 `Start.command`。

```bash
bash start.sh
```

生成的应用在 `.ninjacam/Vision/artifacts/mac/NinjaCam.app`。这是本地构建和临时签名的版本，未经过 Apple 公证。遇到安全提示请检查来源，勿关闭系统防护。

### Windows 10/11 · x64，实验支持

安装 [Git for Windows](https://git-scm.com/download/win) 和 [.NET 10 SDK x64](https://dotnet.microsoft.com/download/dotnet/10.0)（10.0.403 或更高的 10.0.x 版本）。在项目目录打开 **Git Bash**，运行 `bash start.sh`。生成的程序在 `.ninjacam/Vision/artifacts/NinjaCam/Vision.exe`。尚未在 Windows 实机验证。

如果你之前运行过带画面水印的版本，启动脚本会在 `.ninjacam/Vision-ui` 重新构建并打开新版。原目录会保留，应用位置以终端输出为准。

## 会议里怎么用

- **Mac** 需要安装 [OBS Studio](https://obsproject.com/) 30 或更高版本，启动一次并按系统提示批准相机扩展。重启 NinjaCam，在会议软件的视频设置中选择 **OBS Virtual Camera**。使用此方式时不要在 OBS 里同时启动虚拟摄像头。
- **Windows** 本项目只构建程序，不注册虚拟摄像头。如需会议输出，参考 [Vision 官方安装说明](https://github.com/adamosmanski/Vision/tree/v3.1.0) 配置 DirectShow Softcam。也可用 OBS 窗口捕获预览区域，再启用 OBS 的虚拟摄像头。
- 先在会议软件的设置页检查预览，关闭会议软件自己的背景替换。飞书和腾讯会议的兼容性请以本机测试为准。

## 遇到问题

| 现象 | 可以先做什么 |
| --- | --- |
| 按 T 没反应 | 选择一张图片背景，关闭模糊，等模型加载完再点击主窗口 |
| 画面为空 | 手动选择本机摄像头，检查权限并关闭其他占用摄像头的应用 |
| 人消失了，椅子也没了 | 换一张同机位、保留椅子的空景背景 |
| 下载失败 | 检查 GitHub 和 NuGet 是否可访问，保留终端报错，换新目录重试 |
| 只想编译 | 运行 `bash start.sh --build-only`，不会启动摄像头 |

## 源码和许可

NinjaCam 基于 [Vision 3.1.0](https://github.com/adamosmanski/Vision/tree/v3.1.0) 二次开发。乌鸦分身、代码雨、人像分割、手势识别和虚拟摄像头来自 Vision。本版新增红眼动画、中文双特效界面、数字键切换、独立设置和本机构建脚本。

本仓库用 [ninja.patch](ninja.patch) 记录 2026-12-23 的双特效修改，用 [creator.patch](creator.patch) 记录 2026-12-29 的界面署名、微信支持页和项目链接调整。2026-12-29 新增 [redeye.patch](redeye.patch)，为乌鸦分身添加双眼定位和红光动画。构建时获取上游 [固定提交](https://github.com/adamosmanski/Vision/commit/1c4faacedbb695b5120502fa965aff3370587444)，核对提交号后在项目目录内应用补丁。生成的源代码可在 `.ninjacam/Vision` 检查。项目独立保存 NinjaCam 设置，默认不启动手机接收服务，保留桌面摄像头工作流。上游的手机配对入口不适用于本版。

原项目版权归 Adam Osmański 和各贡献者所有。本改版沿用 [GPL-3.0](LICENSE)，详见[第三方组件说明](THIRD-PARTY-NOTICES.md)。本仓库不分发安装包。若再分发修改后的二进制文件，请一并提供对应完整源代码、构建说明和相关许可证。
