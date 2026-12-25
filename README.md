# Network Boost Tool

纯网络加速工具 —— 基于 [SteamTools](https://github.com/BeyondDimension/SteamTools) 精简重构，剔除了账号切换、本地令牌、库存游戏、自动挂卡等与加速无关的功能，仅保留网络加速能力。

[English](./README.en.md) | 简体中文

## ✨ 功能

**网络加速**

- 使用 [YARP](https://github.com/microsoft/reverse-proxy) 构建本地反向代理，以加速访问游戏网站。
- 通过加速服务拦截网络请求，将 JS 脚本注入网页，提供类似浏览器插件的能力。
- 支持加速规则的启用、停用与自定义配置。

> 本仓库为纯加速精简版，不包含原项目的账号切换、本地令牌、库存游戏、自动挂卡、游戏工具等功能。

## 📦 下载

- [GitHub 发行版](https://github.com/fengshuang1038/NetworkBoostTool/releases)

各发行版提供以下平台：

| 平台 | 架构 | 归档包 | 安装版 | 便携版 |
| --- | --- | --- | --- | --- |
| Windows | x64 | zip | ✅ | ✅ |
| Windows | ARM64 | zip | ✅ | ✅ |
| Linux | x64 | tgz | — | — |
| Linux | ARM64 | tgz | — | — |

发行版同时附带 `SHA256SUMS.txt` 校验文件。

**JIT 版与 Native AOT 单文件版**

Windows 的归档包提供两个版本：**JIT 版**（标准版）与 **Native AOT 单文件版**（文件名带 `_aot` 后缀）。AOT 版在编译期生成原生机器码，主程序为单文件、启动更快，且无需随附 .NET 运行时文件。Windows 安装版与便携版默认以 AOT 包为载荷。Linux 暂仅提供 JIT 版归档。

**Windows 安装版（Setup）**

双击 `*_Setup.exe` 按向导安装到当前用户目录（无需管理员权限），会自动创建开始菜单与桌面快捷方式，并登记到系统的「应用和功能」，可从开始菜单的「卸载」入口移除。

**Windows 便携版（Portable）**

双击 `*_Portable.exe` 即用：程序会自动解压到自身所在目录后启动（该目录不可写时改用用户目录），不写注册表、不创建快捷方式，可随 U 盘携带。

**Windows 归档包（zip）**

解压后运行 `Network Boost Tool.exe`。Windows ARM64 包的主程序以 x64 仿真方式运行，需要 Windows 11。

**Linux**

解压后进入目录执行启动脚本（首次需要赋予执行权限）：

```bash
chmod +x "Network Boost Tool.sh"
./"Network Boost Tool.sh"
```

## 🖥 支持的操作系统

已提供发行版的平台：

- Windows 11
- Windows 10 版本 1809（OS 内部版本 17763）或更高版本
- Ubuntu 20.04 或更高版本
- Debian 11 或更高版本
- Fedora 37 或更高版本
- Deepin(UOS) 20 或更高版本

macOS 与 Android 源码可构建，暂未提供发行版。

## ⌨️ 开发环境

- [.NET SDK 11](https://learn.microsoft.com/zh-cn/dotnet/core/whats-new/dotnet-11)（版本要求见 [global.json](./global.json)）
- [Visual Studio 2026](https://visualstudio.microsoft.com/zh-hans/vs)
- [JetBrains Rider](https://www.jetbrains.com/rider)
- [Visual Studio Code](https://code.visualstudio.com)

## 🏗️ 从源码构建

```bash
# 克隆仓库并初始化子模块
git clone --recursive https://github.com/fengshuang1038/NetworkBoostTool.git
cd NetworkBoostTool

# 发布指定平台的发行包（同时产出 JIT 与 Native AOT 单文件包）
dotnet run --project src/BD.WTTS.Client.Tools.Publish/BD.WTTS.Client.Tools.Publish.csproj \
  -c Release --no-launch-profile -- run --rids win-x64 --aot true --msix false --package-format zip
```

`--rids` 可选值：`win-x64`、`win-arm64`、`linux-x64`、`linux-arm64`。`--aot false` 可仅产出 JIT 包。

更多发布说明见 [doc/publish.md](./doc/publish.md)。

## 📚 相关文档

- [项目结构](./src/README.md)
- [发布说明](./doc/publish.md)
- [开源代码库](./doc/open-source-library.md)

## 📄 许可证

[GNU GPL v3.0](./LICENSE)

原项目版权归江苏蒸汽凡星科技有限公司所有；本仓库为二次精简版本，仅声明自身修改部分的版权。
