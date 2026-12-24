#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
删除发布目录中仅用于「崩溃转储 / 托管调试」的组件。

这些文件由 createdump.exe 与调试器使用，程序正常运行期间不会被加载，
去掉后可以显著减小发布包体积，且不影响任何业务功能。

保留 Microsoft.DiaSymReader.Native.amd64.dll —— 运行时在生成异常堆栈时需要它。
"""
import os
import sys

# 仅供 createdump / 调试器使用
DROP_NAMES = {
    "createdump.exe",
    "mscordaccore.dll",
    "mscordbi.dll",
    "mscordcore.dll",
    "mscordaccore_amd64_amd64.dll",
    "createdump.exe.config",
}
DROP_PREFIX = ("mscordaccore_amd64_", "mscordbi_", "mscordcore_")
DROP_EXT = (".pdb",)


def main():
    root = os.path.abspath(sys.argv[1])
    removed = 0
    freed = 0
    for dirpath, _dirnames, filenames in os.walk(root):
        for name in filenames:
            base = os.path.basename(name)
            hit = (base in DROP_NAMES or base.startswith(DROP_PREFIX)
                   or name.endswith(DROP_EXT))
            if not hit:
                continue
            path = os.path.join(dirpath, name)
            size = os.path.getsize(path)
            os.remove(path)
            removed += 1
            freed += size
    print(f"  清理诊断/符号文件 {removed} 个，释放 {freed/1e6:.2f} MB")
    # 移除空目录（运行时自建）
    for dirpath, dirnames, filenames in os.walk(root, topdown=False):
        if dirpath == root:
            continue
        if not dirnames and not filenames:
            try:
                os.rmdir(dirpath)
            except OSError:
                pass
    return 0


if __name__ == "__main__":
    sys.exit(main())
