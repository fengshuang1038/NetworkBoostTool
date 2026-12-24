#!/usr/bin/env bash
# ============================================================================
#  Network Boost Tool —— 发布构建脚本
#  产物：<WS>/SteamTools-NBT-WinX64  以及  <WS>/SteamTools-NBT-WinX64.zip
#
#  体积优化要点：
#   1) 反向代理子进程不再自带一份 .NET 运行时，改为与主程序共用根目录运行时
#   2) 删除仅用于崩溃转储的诊断组件（createdump / mscordaccore / mscordbi）
#   3) 关闭 ReadyToRun 与调试符号，进一步压缩
#
#  说明：每次构建写入全新目录，避免脚本内执行批量删除。
# ============================================================================
set -euo pipefail

export PATH="/c/Users/王峰/.dotnet:$PATH"
export DOTNET_CLI_TELEMETRY_OPTOUT=1
export DOTNET_NOLOGO=1

WS="C:/Users/王峰/WorkBuddy/2026-12-23-08-33-51"
SRC="$WS/SteamTools"
STAMP="$(date +%Y%m%d_%H%M%S)"
BUILD="$WS/_nbt_build_$STAMP"
APP="$BUILD/app"
TMP="$BUILD/tmp"
RPTMP="$BUILD/rp"
ZIP="$WS/SteamTools-NBT-WinX64.zip"
TFM="net11.0-windows10.0.17763.0"
RID="win-x64"
COMMON=(-c Release -p:UsedAvaloniaProducts= -p:DebugType=none -p:DebugSymbols=false -p:PublishReadyToRun=false -p:GeneratePackageOnBuild=false)

mkdir -p "$APP" "$TMP" "$RPTMP"

echo "==> [1/4] 发布主程序 (self-contained $RID, $TFM)"
dotnet publish "$SRC/src/BD.WTTS.Client.Avalonia.App/BD.WTTS.Client.Avalonia.App.csproj" \
  "${COMMON[@]}" -f "$TFM" -r "$RID" --self-contained true -o "$APP"

echo "==> [2/4] 发布加速插件"
dotnet publish "$SRC/src/BD.WTTS.Client.Plugins.Accelerator/BD.WTTS.Client.Plugins.Accelerator.csproj" \
  "${COMMON[@]}" -f "$TFM" -r "$RID" --self-contained false -o "$TMP/plugin"
mkdir -p "$APP/modules/Accelerator"
cp -f "$TMP/plugin/BD.WTTS.Client.Plugins.Accelerator.dll" "$APP/modules/Accelerator/"

echo "==> [3/4] 发布反向代理子进程 (self-contained, 非单文件)"
dotnet publish "$SRC/src/BD.WTTS.Client.Plugins.Accelerator.ReverseProxy/BD.WTTS.Client.Plugins.Accelerator.ReverseProxy.csproj" \
  "${COMMON[@]}" -f net11.0 -r "$RID" --self-contained true \
  -p:WttsPublishReverseProxySingleFile=false -o "$RPTMP"

echo "==> [4/4] 合并子进程依赖到程序根目录并清理"
python "$PKG/merge_reverse_proxy_deps.py" "$RPTMP" "$APP"

echo "==> 清理仅用于崩溃转储的诊断组件（运行时不需要）"
python "$PKG/strip_diagnostics.py" "$APP"

echo "==> 按清单裁剪无用程序集（YARP 不需要的 MVC/Blazor/SignalR 等 + 调试专用件）"
python "$PKG/trim_package.py" "$APP" "$PKG/trim_list.txt"

echo "==> 裁剪非中英文语言资源（卫星资源程序集）"
python "$PKG/trim_language_resources.py" "$APP"

echo "==> 统计"
du -sh "$APP"
find "$APP" -type f | wc -l | sed 's/^/文件数: /'

echo "==> 打包"
powershell -NoProfile -Command "Compress-Archive -Path '$APP/*' -DestinationPath '$ZIP' -CompressionLevel Optimal -Force" >/dev/null
ls -la "$ZIP"
echo "BUILD_DIR=$BUILD"
echo "==> 完成"
