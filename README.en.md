# Network Boost Tool

A pure network acceleration tool — refactored from a trimmed-down [SteamTools](https://github.com/BeyondDimension/SteamTools). Account switching, local authenticator, inventory management, auto card farming and other unrelated features have been removed; only network acceleration is kept.

English | [简体中文](./README.md)

## ✨ Functions

**Network acceleration**

- Uses [YARP](https://github.com/microsoft/reverse-proxy) as a local reverse proxy for faster access to game websites.
- Intercepts network requests through the acceleration service to inject JS scripts into web pages.
- Supports enabling, disabling and customizing acceleration rules.

> This repository is an acceleration-only build. It does not include the original project's account switching, local authenticator, inventory, auto card farming or game tools.

## 📦 Download

- [GitHub Releases](https://github.com/fengshuang1038/NetworkBoostTool/releases)

Each release provides the following platforms:

| Platform | Architecture | Format |
| --- | --- | --- |
| Windows | x64 | zip |
| Windows | ARM64 | zip |
| Linux | x64 | tgz |
| Linux | ARM64 | tgz |

A `SHA256SUMS.txt` checksum file is included with each release.

**Windows**

Extract the archive and run `Network Boost Tool.exe`. On Windows ARM64 the main program runs under x64 emulation, which requires Windows 11.

**Linux**

Extract the archive, enter the directory and run the launcher script (executable permission is required on first use):

```bash
chmod +x "Network Boost Tool.sh"
./"Network Boost Tool.sh"
```

## 🖥 Supported Operating Systems

Platforms with published releases:

- Windows 11
- Windows 10 version 1809 (OS internal version 17763) or higher is required
- Ubuntu 20.04 or higher is required
- Debian 11 or higher is required
- Fedora 37 or higher is required
- Deepin(UOS) 20 or higher is required

macOS and Android can be built from source, but no release packages are published yet.

## ⌨️ Development Environment

- [.NET SDK 11](https://learn.microsoft.com/en-us/dotnet/core/whats-new/dotnet-11) (see [global.json](./global.json) for the required version)
- [Visual Studio 2026](https://visualstudio.microsoft.com/vs)
- [JetBrains Rider](https://www.jetbrains.com/rider)
- [Visual Studio Code](https://code.visualstudio.com)

## 🏗️ Build From Source

```bash
# Clone the repository and initialize submodules
git clone --recursive https://github.com/fengshuang1038/NetworkBoostTool.git
cd NetworkBoostTool

# Publish a release package for the target platform
dotnet run --project src/BD.WTTS.Client.Tools.Publish/BD.WTTS.Client.Tools.Publish.csproj \
  -c Release --no-launch-profile -- run --rids win-x64 --aot false --msix false --package-format zip
```

Available values for `--rids`: `win-x64`, `win-arm64`, `linux-x64`, `linux-arm64`.

See [doc/publish.md](./doc/publish.md) for more publishing details.

## 📚 Documentation

- [Project Structure](./src/README.md)
- [Publishing Guide](./doc/publish.md)
- [Open Source Library](./doc/open-source-library.md)

## 📄 License

[GNU GPL v3.0](./LICENSE)

The original project is copyright © 江苏蒸汽凡星科技有限公司. This repository is a trimmed-down derivative and only claims copyright over its own modifications.
