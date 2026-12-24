#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
把反向代理子进程的发布产物合并进程序根目录，实现与主程序共用同一份 .NET 运行时。

合并规则：
  * 根目录已存在且内容一致的文件 -> 跳过
  * 根目录已存在但内容不同 -> 保留主程序的那一份（构建后需校验其程序集版本不低于子进程版本）
  * 仅子进程拥有的文件 -> 复制到根目录
  * 诊断/符号类文件 -> 直接丢弃
"""
import hashlib
import os
import shutil
import sys

# 仅用于生成崩溃转储，运行时不需要
DROP_NAMES = {
    "createdump.exe",
    "mscordaccore.dll",
    "mscordbi.dll",
}
DROP_PREFIX = ("mscordaccore_amd64_",)
DROP_EXT = (".pdb",)


def md5(path):
    h = hashlib.md5()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main():
    rp_root, out_root = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
    if not os.path.isdir(rp_root) or not os.path.isdir(out_root):
        print("用法: merge_rp.py <rp_publish_dir> <out_dir>")
        return 1

    copied = skipped = dropped = 0
    copied_bytes = 0
    conflicts = []

    for dirpath, _dirnames, filenames in os.walk(rp_root):
        for name in filenames:
            src = os.path.join(dirpath, name)
            rel = os.path.relpath(src, rp_root).replace("\\", "/")
            base = os.path.basename(name)

            if name.endswith(DROP_EXT) or base in DROP_NAMES or base.startswith(DROP_PREFIX):
                dropped += 1
                continue

            dst = os.path.join(out_root, rel)
            os.makedirs(os.path.dirname(dst), exist_ok=True)

            if os.path.exists(dst):
                if md5(src) == md5(dst):
                    skipped += 1
                else:
                    conflicts.append(rel)
                continue

            shutil.copy2(src, dst)
            copied += 1
            copied_bytes += os.path.getsize(src)

    print(f"  合并: 新增 {copied} 个文件 ({copied_bytes/1e6:.1f} MB)，"
          f"复用已有 {skipped} 个，丢弃 {dropped} 个诊断/符号文件")
    if conflicts:
        print(f"  内容不同(保留主程序版本) {len(conflicts)} 个:")
        for c in conflicts[:20]:
            print("    -", c)
    return 0


if __name__ == "__main__":
    sys.exit(main())
