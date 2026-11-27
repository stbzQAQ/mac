# -*- coding: utf-8 -*-
"""从 pbxproj 中准确解析 target 的 24 位 ID，并回填到 xcscheme。"""

import io, os, re

ROOT = r"C:\Users\User\Documents\deepseek-harness\default-workspace\WordPocket"
PBX = os.path.join(ROOT, "WordPocket.xcodeproj", "project.pbxproj")
SCHEME = os.path.join(ROOT, "WordPocket.xcodeproj", "xcshareddata", "xcschemes", "WordPocket.xcscheme")

text = io.open(PBX, encoding="utf-8").read()

# 抓取每个 "ID /* 名称 */ = { ... };" 块
pattern = re.compile(r"^\t\t([0-9A-F]{24}) /\* (.+?) \*/ = \{(.*?)^\t\t\};", re.S | re.M)

app_id = None
test_id = None
for m in pattern.finditer(text):
    oid, name, body = m.group(1), m.group(2), m.group(3)
    if "isa = PBXNativeTarget;" in body:
        if name == "WordPocket":
            app_id = oid
        elif name == "WordPocketTests":
            test_id = oid

print("app:", app_id)
print("test:", test_id)
assert app_id and test_id, "target 解析失败"

scheme = io.open(SCHEME, encoding="utf-8").read()
scheme = scheme.replace("isa = PBXNativeTarget;", app_id, 1)  # 兜底，不应命中
scheme = re.sub(r'BlueprintIdentifier = "[^"]*"', 'BlueprintIdentifier = "%s"' % app_id, scheme)

# 第二处 TestableReference 需要 test target
parts = scheme.split('BlueprintIdentifier = "%s"' % app_id)
if len(parts) >= 4:
    scheme = parts[0] + 'BlueprintIdentifier = "%s"' % app_id + parts[1] \
        + 'BlueprintIdentifier = "%s"' % test_id + parts[2] \
        + 'BlueprintIdentifier = "%s"' % app_id + parts[3]

io.open(SCHEME, "w", encoding="utf-8", newline="\n").write(scheme)
print("scheme updated")
for line in scheme.splitlines():
    if "BlueprintIdentifier" in line:
        print("   ", line.strip())
