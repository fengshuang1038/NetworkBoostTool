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

| Platform | Architecture | Archive | Installer | Portable |
| --- | --- | --- | --- | --- |
| Windows | x64 | zip | ✅ | ✅ |
| Windows | ARM64 | zip | ✅ | ✅ |
| Linux | x64 | tgz | — | — |
| Linux | ARM64 | tgz | — | — |

A `SHA256SUMS.txt` checksum file is included with each release.

**JIT and Native AOT single-file builds**

Windows archives come in two flavors: the **JIT build** (standard) and the **Native AOT single-file build** (file name suffixed with `_aot`). The AOT build is compiled to native machine code ahead of time — the main program is a single file, starts faster, and does not need bundled .NET runtime files. The Windows installer and portable build use the AOT package as their payload by default. Linux archives are JIT builds only for now.

**Windows installer (Setup)**

Run `*_Setup.exe` and follow the wizard. It installs into the current user's profile (no administrator rights required), creates Start Menu and desktop shortcuts, registers itself under "Apps & features", and can be removed from the "Uninstall" entry in the Start Menu.

**Windows portable build (Portable)**

Double-click `*_Portable.exe` and it just runs: the application is extracted next to the executable and started (falling back to the user profile when that directory is not writable). It writes no registry entries and creates no shortcuts, so it can be carried on a USB drive.

**Windows archive (zip)**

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

# Publish a release package for the target platform (produces both JIT and Native AOT single-file packages)
dotnet run --project src/BD.WTTS.Client.Tools.Publish/BD.WTTS.Client.Tools.Publish.csproj \
  -c Release --no-launch-profile -- run --rids win-x64 --aot true --msix false --package-format zip
```

Available values for `--rids`: `win-x64`, `win-arm64`, `linux-x64`, `linux-arm64`. Use `--aot false` to produce JIT packages only.

See [doc/publish.md](./doc/publish.md) for more publishing details.

## 📚 Documentation

- [Project Structure](./src/README.md)
- [Publishing Guide](./doc/publish.md)
- [Open Source Library](./doc/open-source-library.md)

## 📄 License

[GNU GPL v3.0](./LICENSE)

The original project is copyright © 江苏蒸汽凡星科技有限公司. This repository is a trimmed-down derivative and only claims copyright over its own modifications.
