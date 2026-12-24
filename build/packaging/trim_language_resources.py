#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
语言资源裁剪：只保留简体中文与英文的卫星资源程序集。

.NET 的本地化资源以「文化名/xxx.resources.dll」形式随包分发。
本工具面向中文用户，删除其余语种的资源程序集不会影响程序功能
（缺失时框架自动回退到默认语言 / 英文），但可显著减小包体积。

用法: python trim_language_resources.py <package_dir> [keep...]
"""
import os
import shutil
import sys

# 默认保留的文化（简体中文 + 英文）
DEFAULT_KEEP = ("zh-hans", "zh-cn", "zh", "en", "en-us")


def main():
    root = os.path.abspath(sys.argv[1])
    keep = {k.lower() for k in (sys.argv[2:] or DEFAULT_KEEP)}

    removed_dirs = 0
    removed_files = 0
    freed = 0

    for name in sorted(os.listdir(root)):
        full = os.path.join(root, name)
        if not os.path.isdir(full):
            continue
        # 只处理形如 "ru" "ja" "zh-Hant" 的卫星资源目录
        if not any(f.endswith(".resources.dll") for f in os.listdir(full)):
            continue
        if name.lower() in keep:
            continue
        size = 0
        for dirpath, _dirs, files in os.walk(full):
            for fn in files:
                try:
                    size += os.path.getsize(os.path.join(dirpath, fn))
                except OSError:
                    pass
        shutil.rmtree(full, ignore_errors=True)
        removed_dirs += 1
        freed += size
        print(f"  删除语言资源目录 {name}  ({size/1e6:.2f} MB)")

    # 根目录下散落的 .resources.dll（如 Microsoft.VisualStudio.Validation.resources.dll）
    for name in sorted(os.listdir(root)):
        if not name.endswith(".resources.dll"):
            continue
        path = os.path.join(root, name)
        try:
            size = os.path.getsize(path)
            os.remove(path)
            removed_files += 1
            freed += size
        except OSError:
            pass
    if removed_files:
        print(f"  删除根目录散落资源程序集 {removed_files} 个")

    print(f"  语言资源裁剪：{removed_dirs} 个目录 / {removed_files} 个文件，释放 {freed/1e6:.2f} MB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
