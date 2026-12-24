#!/usr/bin/env bash
# ============================================================================
#  Network Boost Tool —— 发布构建脚本（可移植版）
#
#  产物：<BUILD>/app 以及 <OUT_ZIP>
#
#  体积优化要点：
#   1) 反向代理子进程不再自带一份 .NET 运行时，改为与主程序共用根目录运行时
#   2) 删除仅用于崩溃转储的诊断组件（createdump / mscordaccore / mscordbi）
#   3) 关闭 ReadyToRun 与调试符号，进一步压缩
#
#  用法：
#     ./build_nbt.sh                       # 默认 win-x64，源码目录取脚本同级仓库根
#     RID=linux-x64 TFM=net11.0 ./build_nbt.sh
#     SRC=/path/to/repo RID=win-x64 OUT_ZIP=/tmp/nbt.zip ./build_nbt.sh
#
#  环境变量：
#     SRC     源码仓库根目录（默认：脚本所在目录）
#     PKG     裁剪脚本目录（默认：$SRC/build/packaging）
#     RID     运行时标识，默认 win-x64
#     TFM     目标框架，默认 net11.0-windows10.0.17763.0
#     BUILD   构建输出根目录（默认：<TMPDIR>/nbt-build-<时间戳>）
#     OUT_ZIP 最终压缩包路径（默认：<BUILD>/NetworkBoostTool-<RID>.zip）
#
#  说明：每次构建写入全新目录，避免脚本内执行批量删除。
# ============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

export DOTNET_CLI_TELEMETRY_OPTOUT=1
export DOTNET_NOLOGO=1

# dotnet 不在 PATH 时，尝试使用常见安装位置
if ! command -v dotnet >/dev/null 2>&1; then
  for candidate in "$HOME/.dotnet" "/c/Program Files/dotnet"; do
    if [ -x "$candidate/dotnet" ]; then
      export PATH="$candidate:$PATH"
      export DOTNET_ROOT="$candidate"
      break
    fi
  done
fi

# python 解释器（优先 python3，其次 python）
if command -v python3 >/dev/null 2>&1; then
  PY=python3
elif command -v python >/dev/null 2>&1; then
  PY=python
else
  echo "错误：未找到 python / python3 解释器" >&2
  exit 1
fi

SRC="${SRC:-$SCRIPT_DIR}"
PKG="${PKG:-$SRC/build/packaging}"
RID="${RID:-win-x64}"
TFM="${TFM:-net11.0-windows10.0.17763.0}"

STAMP="$(date +%Y%m%d_%H%M%S)"
BUILD="${BUILD:-${TMPDIR:-/tmp}/nbt-build-$STAMP}"
APP="$BUILD/app"
TMP="$BUILD/tmp"
RPTMP="$BUILD/rp"
OUT_ZIP="${OUT_ZIP:-$BUILD/NetworkBoostTool-$RID.zip}"

if [ ! -d "$SRC/src/BD.WTTS.Client.Avalonia.App" ]; then
  echo "错误：SRC 指向的目录不是源码仓库根（$SRC）" >&2
  exit 1
fi
if [ ! -d "$PKG" ]; then
  echo "错误：找不到裁剪脚本目录 $PKG" >&2
  exit 1
fi

COMMON=(-c Release -p:UsedAvaloniaProducts= -p:DebugType=none -p:DebugSymbols=false \
        -p:PublishReadyToRun=false -p:GeneratePackageOnBuild=false)

mkdir -p "$APP" "$TMP" "$RPTMP"

echo "==> 配置"
echo "    SRC     = $SRC"
echo "    PKG     = $PKG"
echo "    RID     = $RID"
echo "    TFM     = $TFM"
echo "    BUILD   = $BUILD"
echo "    OUT_ZIP = $OUT_ZIP"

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
"$PY" "$PKG/merge_reverse_proxy_deps.py" "$RPTMP" "$APP"

echo "==> 清理仅用于崩溃转储的诊断组件（运行时不需要）"
"$PY" "$PKG/strip_diagnostics.py" "$APP"

echo "==> 按清单裁剪无用程序集（YARP 不需要的 MVC/Blazor/SignalR 等 + 调试专用件）"
"$PY" "$PKG/trim_package.py" "$APP" "$PKG/trim_list.txt"

echo "==> 裁剪非中英文语言资源（卫星资源程序集）"
"$PY" "$PKG/trim_language_resources.py" "$APP"

echo "==> 统计"
du -sh "$APP"
find "$APP" -type f | wc -l | sed 's/^/文件数: /'

echo "==> 打包 -> $OUT_ZIP"
if command -v zip >/dev/null 2>&1; then
  (cd "$APP" && zip -qr "$OUT_ZIP" .)
elif command -v powershell >/dev/null 2>&1; then
  powershell -NoProfile -Command "Compress-Archive -Path '$APP/*' -DestinationPath '$OUT_ZIP' -CompressionLevel Optimal -Force" >/dev/null
else
  echo "错误：找不到 zip 或 powershell，无法打包" >&2
  exit 1
fi
ls -la "$OUT_ZIP"
echo "BUILD_DIR=$BUILD"
echo "==> 完成"
