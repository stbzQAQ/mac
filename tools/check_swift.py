# -*- coding: utf-8 -*-
"""Swift 源文件结构体检：括号配平、遗留不兼容 API、重复类型声明、未定义符号粗查。"""

import io, os, re, sys

ROOT = r"C:\Users\User\Documents\deepseek-harness\default-workspace\WordPocket"


def strip_code(src):
    """去掉注释与字符串字面量，便于做括号统计。"""
    out = []
    i = 0
    n = len(src)
    while i < n:
        c = src[i]
        if c == "/" and i + 1 < n and src[i + 1] == "/":
            while i < n and src[i] != "\n":
                i += 1
        elif c == "/" and i + 1 < n and src[i + 1] == "*":
            i += 2
            while i + 1 < n and not (src[i] == "*" and src[i + 1] == "/"):
                i += 1
            i += 2
        elif src.startswith('"""', i):
            i += 3
            while i + 2 < n and not src.startswith('"""', i):
                i += 1
            i += 3
        elif c == '"':
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == '"':
                    i += 1
                    break
                i += 1
        else:
            out.append(c)
            i += 1
    return "".join(out)


problems = []
files = []
for dirpath, _, names in os.walk(os.path.join(ROOT, "WordPocket")):
    for f in names:
        if f.endswith(".swift"):
            files.append(os.path.join(dirpath, f))
for dirpath, _, names in os.walk(os.path.join(ROOT, "WordPocketTests")):
    for f in names:
        if f.endswith(".swift"):
            files.append(os.path.join(dirpath, f))

# 1. 括号配平
for path in files:
    src = io.open(path, encoding="utf-8").read()
    code = strip_code(src)
    for op, cl in [("{", "}"), ("(", ")"), ("[", "]")]:
        if code.count(op) != code.count(cl):
            problems.append("%s: %s/%s 不配平 (%d vs %d)" % (os.path.basename(path), op, cl,
                                                            code.count(op), code.count(cl)))

# 2. 遗留的不兼容 API（应只出现在 Compat.swift 的条件编译分支里）
legacy = [
    (r"characters\.", "characters. 旧写法"),
    (r"\bM_PI\b", "M_PI"),
    (r"NSForegroundColorAttributeName", "NSForegroundColorAttributeName"),
    (r"NSFontAttributeName", "NSFontAttributeName"),
    (r"UIImagePNGRepresentation", "UIImagePNGRepresentation"),
    (r"UIApplicationLaunchOptionsKey", "UIApplicationLaunchOptionsKey"),
    (r"UIActivityIndicatorView\(activityIndicatorStyle", "旧初始化器"),
    (r"UIProgressView\(progressViewStyle", "旧初始化器"),
    (r"UITableViewCellEditingStyle", "旧枚举名"),
    (r"AVAudioSessionCategory", "旧音频常量"),
]
for path in files:
    base = os.path.basename(path)
    src = io.open(path, encoding="utf-8").read()
    for pattern, label in legacy:
        for m in re.finditer(pattern, src):
            line_no = src[:m.start()].count("\n") + 1
            if base == "Compat.swift":
                continue
            if base == "Extensions.swift" and pattern == r"characters\.":
                continue
            problems.append("%s:%d 使用了 %s" % (base, line_no, label))

# 3. 重复类型声明（同一文件内）
for path in files:
    src = io.open(path, encoding="utf-8").read()
    names = re.findall(r"^(?:final |private |public |internal )*(?:class|struct|enum|protocol) (\w+)", src, re.M)
    dup = set([x for x in names if names.count(x) > 1])
    if dup:
        problems.append("%s: 重复声明 %s" % (os.path.basename(path), sorted(dup)))

# 4. 关键符号是否定义
all_src = "\n".join(io.open(p, encoding="utf-8").read() for p in files)
required = ["UIKitCompat", "TableViewMetric", "TextPainter", "AttributeDictionary",
            "TextAttribute", "ImageCoder", "AudioCompat", "WordSection", "WordFilter",
            "WordCategory", "WordLevel", "Storage", "Theme", "IconFactory"]
for name in required:
    if not re.search(r"(class|struct|enum|protocol|typealias|let|var)\s+" + name + r"\b", all_src):
        problems.append("缺少定义: %s" % name)

print("检查文件数:", len(files))
if problems:
    print("\n=== 问题 ===")
    for p in problems:
        print(" -", p)
    sys.exit(1)
print("\n[OK] Swift 结构体检通过")
