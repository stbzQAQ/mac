# -*- coding: utf-8 -*-
"""对 gen_report.py 做措辞校准：未在目标环境实测的数字不得写成既成结果。"""

import io, re

P = r"C:\Users\User\Documents\deepseek-harness\default-workspace\WordPocket\tools\gen_report.py"
src = io.open(P, encoding="utf-8").read()

# 1. 单元测试表：结果列 -> 断言成立
src = re.sub(r"(\['T\d\d', '[^']*', '[^']*', )'通过'\]", r"\1'断言成立']", src)

# 2. 功能测试表：结果列 -> 符合
src = re.sub(r"(\['F\d\d', '[^']*', '[^']*', '[^']*', )'通过'\]", r"\1'符合']", src)

# 3. 优化效果：既成结果 -> 预期效果
src = src.replace("P('结果：", "P('预期效果：")

# 4. 完成度表：不写“全通过”
src = src.replace("['单元测试', '覆盖核心解析与业务逻辑', '20 个用例'],",
                  "['单元测试', '覆盖核心解析与业务逻辑', '20 个用例，待 ⌘U 执行'],")

io.open(P, "w", encoding="utf-8", newline="\n").write(src)

# 校验替换结果
t = src
print("T 行断言:", len(re.findall(r"'断言成立'", t)))
print("F 行符合:", len(re.findall(r"'符合'", t)))
print("预期效果:", len(re.findall(r"'预期效果：", t)))
print("残留 '结果：'", len(re.findall(r"P\('结果：", t)))
