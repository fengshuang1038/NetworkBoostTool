#!/usr/bin/env python3
"""
发布包裁剪器：按清单删除无用文件，并同步清理 deps.json 中对应的 runtime/native 条目，
避免宿主在运行时解析到已被删除的文件。

用法: python trim_package.py <package_dir> [list_file]
"""
import json
import os
import sys


def load_list(path):
    """Parse the trim list.

    Each line is "<file name> [# comment]". A line whose first non-space
    character is '#' is a full-line comment and is skipped entirely.
    """
    names = []
    with open(path, encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            # strip trailing comment
            idx = line.find("#")
            if idx >= 0:
                line = line[:idx].strip()
            if line:
                names.append(line)
    return names


def strip_deps(root, removed_basenames):
    """Remove runtime/native entries pointing at deleted files so the host
    does not attempt to resolve them."""
    touched = 0
    for dj in sorted(os.listdir(root)):
        if not dj.endswith(".deps.json"):
            continue
        path = os.path.join(root, dj)
        with open(path, encoding="utf-8") as f:
            d = json.load(f)
        changed = False
        for target in d.get("targets", {}).values():
            for lib in target.values():
                for sec in ("runtime", "native"):
                    entries = lib.get(sec)
                    if not entries:
                        continue
                    for key in list(entries.keys()):
                        base = os.path.basename(key.replace("\\", "/"))
                        if base in removed_basenames:
                            del entries[key]
                            changed = True
        if changed:
            with open(path, "w", encoding="utf-8") as f:
                json.dump(d, f, indent=2)
            touched += 1
    return touched


def main():
    if len(sys.argv) < 2:
        print("usage: trim_package.py <package_dir> [list_file]")
        return 2
    root = sys.argv[1]
    list_file = sys.argv[2] if len(sys.argv) > 2 else os.path.join(
        os.path.dirname(os.path.abspath(__file__)), "_trim_list.txt")

    names = load_list(list_file)
    removed = []
    missing = []
    for name in names:
        target = None
        for dp, dn, fn in os.walk(root):
            if name in fn:
                target = os.path.join(dp, name)
                break
        if target is None:
            missing.append(name)
            continue
        os.remove(target)
        removed.append(name)

    touched = strip_deps(root, set(removed)) if removed else 0
    print(f"    删除文件 {len(removed)} 个, 清理 deps.json {touched} 个")
    if missing:
        print(f"    (清单中未找到: {', '.join(missing)})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
