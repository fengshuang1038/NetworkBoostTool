#!/bin/bash
run_path=$(cd -- "$(dirname -- "$0")" && pwd) || exit 1

# 发行包布局：
#   自包含(JIT)包  -> assemblies/Network Boost Tool 为可执行文件
#   Native AOT 包   -> 根目录下的 Network Boost Tool 为可执行文件
# 两者都优先直接执行可执行文件。
for candidate in "$run_path/Network Boost Tool" "$run_path/assemblies/Network Boost Tool"; do
    if [ -f "$candidate" ] && [ -x "$candidate" ] && [ ! -L "$candidate" ]; then
        exec "$candidate" "$@"
    fi
done

# 回退：框架依赖发行包，使用随包提供的 .NET 运行时启动。
assembly="$run_path/assemblies/Network Boost Tool.dll"
dotnet_path="$run_path/dotnet"
dotnet_exec="$dotnet_path/dotnet"
if [ ! -f "$assembly" ] || [ ! -x "$dotnet_exec" ]; then
    printf 'Network Boost Tool: the application executable or bundled runtime is missing.\n' >&2
    exit 1
fi

export DOTNET_ROOT="$dotnet_path"
link_exec="$run_path/Network Boost Tool"
if [ ! -L "$link_exec" ]; then
    ln -s -- "$dotnet_exec" "$link_exec" || exit 1
fi
exec "$link_exec" "$assembly" "$@"
