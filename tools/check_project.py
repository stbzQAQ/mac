# -*- coding: utf-8 -*-
"""校验 project.pbxproj：ID 唯一、引用闭合、源文件齐全、括号配平。"""

import io, os, re, sys

ROOT = r"C:\Users\User\Documents\deepseek-harness\default-workspace\WordPocket"
PBX = os.path.join(ROOT, "WordPocket.xcodeproj", "project.pbxproj")

text = io.open(PBX, encoding="utf-8").read()
problems = []

# 1. 括号 / 引号配平
for ch_open, ch_close in [("{", "}"), ("(", ")")]:
    if text.count(ch_open) != text.count(ch_close):
        problems.append("括号不配平: %s=%d %s=%d" % (ch_open, text.count(ch_open), ch_close, text.count(ch_close)))

# 2. 所有对象定义 ID 唯一
defs = re.findall(r"^\t\t([0-9A-F]{24})(?: /\*[^*]*\*/)? = \{", text, re.M)
seen = {}
for d in defs:
    seen[d] = seen.get(d, 0) + 1
dups = {k: v for k, v in seen.items() if v > 1}
if dups:
    problems.append("重复定义的对象 ID: %s" % dups)

# 3. 所有引用都能找到定义
refs = set(re.findall(r"\b([0-9A-F]{24})\b", text))
missing = refs - set(seen.keys())
if missing:
    problems.append("引用了未定义的对象: %s" % sorted(missing))

# 4. 源文件存在性
for m in re.finditer(r'isa = PBXFileReference; lastKnownFileType = sourcecode\.swift; path = ([^;]+);', text):
    name = m.group(1)
    found = False
    for sub in ("WordPocket", "WordPocketTests"):
        p = os.path.join(ROOT, sub, name)
        if os.path.isfile(p):
            found = True
            break
    if not found:
        # 可能在子目录
        for dirpath, _, files in os.walk(os.path.join(ROOT, "WordPocket")):
            if name in files:
                found = True
                break
    if not found:
        problems.append("缺少源文件: %s" % name)

# 5. 磁盘上的 swift 文件是否都被工程收录
in_project = set(re.findall(r'lastKnownFileType = sourcecode\.swift; path = ([^;]+);', text))
on_disk = set()
for dirpath, _, files in os.walk(os.path.join(ROOT, "WordPocket")):
    for f in files:
        if f.endswith(".swift"):
            on_disk.add(f)
for dirpath, _, files in os.walk(os.path.join(ROOT, "WordPocketTests")):
    for f in files:
        if f.endswith(".swift"):
            on_disk.add(f)
not_included = on_disk - in_project
if not_included:
    problems.append("磁盘上有但工程未收录: %s" % sorted(not_included))

print("对象定义数:", len(seen))
print("源文件引用数:", len(in_project))
print("磁盘 swift 文件数:", len(on_disk))
if problems:
    print("\n=== 发现问题 ===")
    for p in problems:
        print(" -", p)
    sys.exit(1)
print("\n[OK] pbxproj 结构校验通过")
