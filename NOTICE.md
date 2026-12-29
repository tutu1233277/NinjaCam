# NinjaCam 项目署名与修改记录

NinjaCam 基于 [Vision 3.1.0](https://github.com/adamosmanski/Vision/tree/v3.1.0) 二次开发。原项目版权归 Adam Osmański 和各贡献者所有。乌鸦分身、代码雨、人像分割、手势识别和虚拟摄像头来自 Vision。

本改版沿用 [GPL-3.0](LICENSE)。第三方组件及其许可见[第三方组件说明](THIRD-PARTY-NOTICES.md)。

## 本版修改

| 日期 | 补丁 | 内容 |
| --- | --- | --- |
| 2026-12-23 | [ninja.patch](ninja.patch) | 中文双特效界面、数字键切换、独立设置和本机构建脚本 |
| 2026-12-29 | [creator.patch](creator.patch) | 界面署名、微信支持页和项目链接 |
| 2026-12-29 | [languages.patch](languages.patch) | 保留简体中文和英语 |
| 2026-12-29 | [cartoon.patch](cartoon.patch) | 桌面主题和特效插画 |

## 获取源码

[启动脚本](start.sh) 获取并核对 Vision 的[固定提交](https://github.com/adamosmanski/Vision/commit/1c4faacedbb695b5120502fa965aff3370587444)，然后在本机应用补丁。首次安装后可在 `.ninjacam/Vision` 查看源码。升级时请以终端输出的实际构建目录为准。

NinjaCam 独立保存设置，默认不启动手机接收服务，保留桌面摄像头工作流。上游的手机配对入口不适用于本版。

本仓库不分发安装包。若再分发修改后的二进制文件，请一并提供对应完整源代码、构建说明和相关许可证。

[返回使用说明](README.md)
