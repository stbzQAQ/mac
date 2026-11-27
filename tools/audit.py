# -*- coding: utf-8 -*-
"""
WordPocket 代码审计：把「文档声称的功能」逐条回到源码里找实现证据，
并做四类一致性检查（selector / 协议方法 / 成员引用 / 导航目标）。

输出：控制台报告 + docs/功能实现核对表.md
"""

import io, os, re, sys, json

ROOT = r"C:\Users\User\Documents\deepseek-harness\default-workspace\WordPocket"
APP = os.path.join(ROOT, "WordPocket")
TEST = os.path.join(ROOT, "WordPocketTests")

FILES = {}
for base in (APP, TEST):
    for dirpath, _, names in os.walk(base):
        for f in names:
            if f.endswith(".swift"):
                p = os.path.join(dirpath, f)
                FILES[os.path.relpath(p, ROOT).replace("\\", "/")] = io.open(p, encoding="utf-8").read()

ALL = "\n".join(FILES.values())


def strip_code(src):
    """剥离注释与字符串字面量，避免注释里的文件名、界面文案干扰静态检查。"""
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


# 仅代码（去注释、去字符串），用于一致性检查
CODE = dict((p, strip_code(s)) for p, s in FILES.items())
ALL_CODE = "\n".join(CODE.values())


def find_all(pattern, text=None, flags=re.M):
    return [(m.start(), m.group(0)) for m in re.finditer(pattern, text if text is not None else ALL, flags)]


def line_of(path, idx):
    return FILES[path][:idx].count("\n") + 1


def locate(pattern, flags=re.M, prefer=None):
    """返回第一个命中的 (相对路径, 行号, 命中文本)。
    prefer 为优先查找的文件名——避免证据落到「关于」页的功能清单文字上。"""
    if prefer:
        for path, src in FILES.items():
            if os.path.basename(path) != prefer:
                continue
            m = re.search(pattern, src, flags)
            if m:
                return path, src[:m.start()].count("\n") + 1, m.group(0)
    for path, src in FILES.items():
        m = re.search(pattern, src, flags)
        if m:
            return path, src[:m.start()].count("\n") + 1, m.group(0)
    return None, 0, None


# 每条功能的「主实现文件」，用于把证据定位到正确的源码位置
HINTS = {
    "M01": "User.swift", "M02": "UserStore.swift", "M03": "UserStore.swift",
    "M04": "UserStore.swift", "M05": "SettingsViewController.swift",
    "M06": "WordStore.swift", "M07": "WordListViewController.swift",
    "M08": "WordListViewController.swift", "M09": "WordListViewController.swift",
    "M10": "WordStore.swift", "M11": "TodayStudyViewController.swift",
    "M12": "StarRatingView.swift", "M13": "TodayStudyViewController.swift",
    "M14": "TodayStudyViewController.swift", "M15": "TodayStudyViewController.swift",
    "M16": "WordListViewController.swift", "M17": "WordListViewController.swift",
    "M18": "AddWordViewController.swift", "M19": "Extensions.swift",
    "M20": "RootTabBarController.swift", "M21": "AppDelegate.swift",
    "M22": "WordListViewController.swift", "M23": "WordListViewController.swift",
    "M24": "WordListViewController.swift", "M25": "DictionaryService.swift",
    "M26": "WordListViewController.swift", "M27": "AppConfig.swift",
    "M28": "AppDelegate.swift",
    "O01": "WordListViewController.swift", "O02": "AudioService.swift",
    "O03": "AppConfig.swift", "O04": "AddWordViewController.swift",
    "O05": "DictionaryService.swift", "O06": "WordStore.swift",
    "O07": "WordStore.swift", "O08": "WrongBookViewController.swift",
    "O09": "Word.swift", "O10": "BarChartView.swift", "O11": "StatsViewController.swift",
}


# =====================================================================
# 一、功能核对表：文档声称 → 源码证据
# =====================================================================
# 每条: (编号, 分类, 功能描述, 证据正则列表(全部需命中), 说明)
FEATURES = [
    # ---------- 必做：表视图 ----------
    ("M01", "必做", "系统管理员登录", [r"case admin", r"AppConfig\.adminAccount", r"roleType\.title"], "UserRole.admin + 预置账号"),
    ("M02", "必做", "普通用户登录", [r"func login\(username", r"\.failure\(\"密码错误"], "UserStore.login 校验"),
    ("M03", "必做", "用户注册", [r"func register\(username", r"用户名已被占用"], "UserStore.register"),
    ("M04", "必做", "密码找回", [r"func resetPassword\(", r"class ForgotPasswordViewController"], "重置本地密码"),
    ("M05", "必做", "静态表视图（3 个固定分组）", [r"style: \.grouped", r"return 3\s*$", r"学习偏好", r"数据管理", r"系统信息"], "SettingsViewController"),
    ("M06", "必做", "动态表视图：实时增删", [r"func add\(_ word: Word\) -> Bool", r"func remove\(word: Word\)"], "增删接口"),
    ("M07", "必做", "动态表视图：左滑删除", [r"commit editingStyle", r"titleForDeleteConfirmationButtonForRowAt"], "系统编辑手势"),
    ("M08", "必做", "动态表视图：行高自适应", [r"TableViewMetric\.automaticDimension", r"estimatedRowHeight"], "自动行高"),
    ("M09", "必做", "动态表视图：单元格复用优化", [r"dequeueReusableCell\(withIdentifier", r"prepareForReuse"], "复用 + 重置"),
    ("M10", "必做", "200 条以上压测能力", [r"generateStressTestWords"], "压测数据生成"),

    # ---------- 必做：控件 ----------
    ("M11", "必做", "UILabel 展示拼写/释义/音标", [r"spellingLabel", r"phoneticLabel", r"meaningLabel"], "卡片与列表"),
    ("M12", "必做", "UIImageView 星级标识", [r"class StarRatingView", r"imageView\.image = IconFactory\.star"], "Core Graphics 绘制"),
    ("M13", "必做", "UIButton 卡片翻转", [r"transitionFlipFromRight", r"flipButton"], "翻转动画"),
    ("M14", "必做", "UIButton 标记掌握", [r"knowButton", r"StudyStore\.shared\.markMastered"], "掌握操作"),
    ("M15", "必做", "UISlider 每日目标实时回显", [r"goalSlider", r"goalChanged", r"goalValueLabel\.text"], "实时数值"),
    ("M16", "必做", "UISegmentedControl 分类切换", [r"UISegmentedControl\(items: \[\"全部\", \"待复习\", \"已掌握\"\]\)", r"filterChanged"], "三态切换"),
    ("M17", "必做", "UISearchBar 实时搜索", [r"UISearchBar", r"textDidChange"], "即时过滤"),
    ("M18", "必做", "UIActivityIndicatorView 加载动画", [r"UIKitCompat\.makeIndicator", r"startAnimating", r"stopAnimating"], "联网等待"),
    ("M19", "必做", "UIAlertController 异常处理", [r"UIAlertController", r"重复添加", r"网络不可用"], "无网/重复/确认"),

    # ---------- 必做：导航 ----------
    ("M20", "必做", "UITabBarController 根框架", [r"class RootTabBarController: UITabBarController", r"viewControllers = \[today, library, mine\]"], "3 个主 Tab"),
    ("M21", "必做", "UINavigationController 层级跳转", [r"UINavigationController\(rootViewController", r"navigationController\?\.pushViewController"], "树形导航"),
    ("M22", "必做", "模态跳转 + dismiss 返回", [r"present\(nav, animated: true", r"dismiss\(animated: true", r"modalPresentationStyle"], "添加页/打卡页"),

    # ---------- 必做：协议 ----------
    ("M23", "必做", "UITableViewDataSource", [r"UITableViewDataSource", r"func tableView\(_ tableView: UITableView, numberOfRowsInSection", r"cellForRowAt"], "已实现"),
    ("M24", "必做", "UITableViewDelegate", [r"UITableViewDelegate", r"didSelectRowAt", r"titleForHeaderInSection"], "已实现"),
    ("M25", "必做", "NSURLSessionDataDelegate", [r"NSURLSessionDataDelegate", r"didReceive data: Data", r"didCompleteWithError"], "已实现"),
    ("M26", "必做", "UISearchBarDelegate", [r"UISearchBarDelegate", r"searchBar\(_ searchBar: UISearchBar, textDidChange"], "已实现"),

    # ---------- 必做：存储 ----------
    ("M27", "必做", "单词与用户数据本地存储", [r"words\.json", r"users\.json", r"writeArray"], "JSON 落盘"),
    ("M28", "必做", "断网可运行（不依赖网络启动）", [r"bootstrapIfNeeded\(\)", r"readArray"], "种子数据本地"),

    # ---------- 选做：入门 ----------
    ("O01", "选做-入门", "A-Z 侧边索引", [r"sectionIndexTitles", r"sectionForSectionIndexTitle"], "分节 + 索引"),
    ("O02", "选做-入门", "AVFoundation 原声朗读 + 循环", [r"AVSpeechSynthesizer", r"remainingLoops", r"AVSpeechSynthesizerDelegate"], "循环朗读"),
    ("O03", "选做-入门", "公开词典 API GET 请求", [r"api\.dictionaryapi\.dev", r"URLSession\(configuration"], "URLSession"),
    ("O04", "选做-入门", "三类网络场景（正常/弱网/断网）", [r"noNetwork", r"notFound", r"invalidResponse", r"已切换为手动添加模式"], "错误归类"),
    ("O05", "选做-入门", "防内存泄漏（退出取消请求）", [r"func cancel\(\)", r"DictionaryService\.shared\.cancel\(\)", r"deinit"], "deinit 取消"),
    ("O06", "选做-入门", "JSON 导出备份", [r"func exportJSON", r"UIActivityViewController"], "分享导出"),
    ("O07", "选做-入门", "JSON 导入 + 字段缺失兼容", [r"func importJSON", r"as\? String\) \?\?", r"ImportError"], "容错解析"),
    ("O08", "选做-入门", "错题本（三种错误原因）", [r"class WrongBookViewController", r"完全遗忘", r"部分遗忘", r"忘记中文词义"], "原因分类"),

    # ---------- 选做：中级 ----------
    ("O09", "选做-中级", "艾宾浩斯智能复习", [r"reviewIntervals", r"func advanceReviewStage", r"func resetReviewStage"], "6 阶曲线"),
    ("O10", "选做-中级", "近 7 天学习趋势可视化", [r"class BarChartView", r"func trend\(days", r"chartView\.data"], "自绘柱状图"),
    ("O11", "选做-中级", "词库分布可视化", [r"rebuildBreakdown", r"makeProgressRow"], "分类/难度占比"),
]

# =====================================================================
# 二、一致性检查
# =====================================================================
problems = []

# 2.1 selector 完整性：addTarget/#selector 必须能找到 @objc func
selectors = set()
for path, src in CODE.items():
    for m in re.finditer(r"#selector\((\w+)(?:\([^)]*\))?\)", src):
        selectors.add((path, m.group(1)))

for path, name in sorted(selectors):
    src = CODE[path]
    if not re.search(r"@objc\s+(?:private\s+|fileprivate\s+|public\s+)?func\s+" + name + r"\b", src):
        # 也可能定义在同文件的其他类，或系统方法
        if not re.search(r"func\s+" + name + r"\b", src):
            problems.append(("SELECTOR", "%s 使用 #selector(%s) 但找不到对应方法" % (path, name)))

# 2.2 协议必需方法
PROTOCOLS = {
    "UITableViewDataSource": [
        r"func tableView\(_ tableView: UITableView, numberOfRowsInSection section: Int\) -> Int",
        r"func tableView\(_ tableView: UITableView, cellForRowAt indexPath: IndexPath\) -> UITableViewCell",
    ],
    "UITableViewDelegate": [
        r"func tableView\(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath\)",
    ],
    "NSURLSessionDataDelegate": [
        r"func urlSession\(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data\)",
        r"func urlSession\(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error\?\)",
    ],
    "UISearchBarDelegate": [
        r"func searchBar\(_ searchBar: UISearchBar, textDidChange searchText: String\)",
    ],
    "AVSpeechSynthesizerDelegate": [
        r"func speechSynthesizer\(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance\)",
    ],
    "UIDocumentPickerDelegate": [
        r"func documentPicker\(_ controller: UIDocumentPickerViewController, didPickDocumentAt url: URL\)",
    ],
}

for path, src in CODE.items():
    for proto, methods in PROTOCOLS.items():
        # 只在类型声明的继承列表里找（class X: Y, Proto）
        if re.search(r"^\s*(?:final\s+)?class\s+\w+\s*:[^{]*\b" + proto + r"\b", src, re.M):
            for meth in methods:
                if not re.search(meth, src):
                    problems.append(("PROTOCOL", "%s 声明实现 %s 但缺少方法 %s" % (path, proto, meth[:60])))

# 2.3 成员引用：OurType.member 必须存在
declared = {}      # type -> set(members)
type_names = set()

for path, src in CODE.items():
    for m in re.finditer(r"^(?:final\s+|private\s+|public\s+|internal\s+|open\s+)*(?:class|struct|enum|protocol)\s+(\w+)", src, re.M):
        type_names.add(m.group(1))
    for m in re.finditer(r"^\s*(?:private\s+)?(?:enum|struct|class)\s+(\w+)\s*[:{]", src, re.M):
        type_names.add(m.group(1))

# 用花括号配对抽取每个类型体
def extract_body(src, start_idx):
    depth = 0
    i = start_idx
    while i < len(src):
        if src[i] == "{":
            depth += 1
        elif src[i] == "}":
            depth -= 1
            if depth == 0:
                return src[start_idx:i + 1]
        i += 1
    return src[start_idx:]

def collect_members(body):
    members = set()
    for m in re.finditer(r"\b(?:let|var)\s+(\w+)", body):
        members.add(m.group(1))
    for m in re.finditer(r"\bfunc\s+(\w+)", body):
        members.add(m.group(1))
    for m in re.finditer(r"^\s*case\s+(\w+)", body, re.M):
        members.add(m.group(1))
    for m in re.finditer(r"\btypealias\s+(\w+)", body):
        members.add(m.group(1))
    for m in re.finditer(r"\b(?:enum|struct|class)\s+(\w+)", body):
        members.add(m.group(1))
    # 多 case 一行: case easy = 1
    for m in re.finditer(r"case\s+([\w\s,=0-9]+)$", body, re.M):
        for token in re.split(r"[,\s=]+", m.group(1)):
            if token and re.match(r"^[A-Za-z_]\w*$", token):
                members.add(token)
    return members

for path, src in CODE.items():
    for m in re.finditer(r"^(?:final\s+|private\s+|public\s+|internal\s+|open\s+)*(?:class|struct|enum|protocol)\s+(\w+)[^{]*\{", src, re.M):
        name = m.group(1)
        body = extract_body(src, m.end() - 1)
        declared.setdefault(name, set()).update(collect_members(body))
    for m in re.finditer(r"^extension\s+([\w.]+)\s*[:{]", src, re.M):
        name = m.group(1).split(".")[-1]
        body = extract_body(src, m.end() - 1)
        declared.setdefault(name, set()).update(collect_members(body))

OUR = set(declared.keys())
WHITELIST = set("""
UIView UIViewController UILabel UIImageView UIButton UISlider UISegmentedControl UISearchBar
UITableView UITableViewCell UIStackView UIAlertController UIActivityIndicatorView UIProgressView
UINavigationController UITabBarController UITabBarItem UIBarButtonItem UIWindow UIApplication
UIColor UIFont UIImage UIScreen UIScrollView UIEdgeInsets UIGraphics UIImageView UIBezierPath
UIActivityViewController UIDocumentPickerViewController UISwitch UIStepper UIDevice
String Int Double Float Bool Array Dictionary Optional Set Character Date Data URL UUID
FileManager UserDefaults NSURLSession URLSession NSJSONSerialization JSONSerialization
DateFormatter Calendar Locale CharacterSet TimeInterval IndexPath CGFloat CGSize CGPoint CGRect
DispatchQueue UIViewAnimationOptions UITableViewCellStyle UITableViewRowAnimation
AVSpeechSynthesizer AVSpeechUtterance AVSpeechSynthesisVoice AVAudioPlayer AVAudioSession
UIApplicationDelegate UINotificationFeedbackGenerator NSObject Error NSURLError
NSAttributedStringKey NSMutableParagraphStyle NSAttributedString
UITableViewAutomaticDimension UITableViewCellEditingStyle
""".split())

member_refs = {}
for path, src in CODE.items():
    for m in re.finditer(r"\b([A-Z]\w+)\.(\w+)", src):
        t, mem = m.group(1), m.group(2)
        if mem in ("self", "Type", "init", "alloc"):
            continue
        if t in OUR:
            member_refs.setdefault((t, mem), []).append((path, src[:m.start()].count("\n") + 1))

for (t, mem), locs in sorted(member_refs.items()):
    if mem in declared.get(t, set()):
        continue
    # 继承自 UIKit 的成员（如 UILabel.text）不追究
    if t in WHITELIST:
        continue
    problems.append(("MEMBER", "%s.%s 未在 %s 中声明（%s:%d 首次引用）"
                     % (t, mem, t, locs[0][0], locs[0][1])))

# 2.4 导航目标类存在性
for path, src in CODE.items():
    for m in re.finditer(r"(?:pushViewController|rootViewController:\s*|present\()\s*\(?([A-Z]\w+)\(\)", src):
        cls = m.group(1)
        if cls not in OUR:
            problems.append(("NAV", "%s 跳转到未定义类 %s" % (path, cls)))

# 2.5 工程文件收录
pbx = io.open(os.path.join(ROOT, "WordPocket.xcodeproj", "project.pbxproj"), encoding="utf-8").read()
in_project = set(re.findall(r'lastKnownFileType = sourcecode\.swift; path = ([^;]+);', pbx))
on_disk = set(os.path.basename(p) for p in FILES)
if on_disk - in_project:
    problems.append(("PROJECT", "工程未收录: %s" % sorted(on_disk - in_project)))

# =====================================================================
# 三、汇总输出
# =====================================================================
rows = []
fail = 0
for code, cat, desc, patterns, note in FEATURES:
    hits = []
    ok = True
    prefer = HINTS.get(code)
    for pat in patterns:
        path, line, text = locate(pat, prefer=prefer)
        if path is None:
            ok = False
            hits.append("缺失")
        else:
            hits.append("%s:%d" % (path.split("/")[-1], line))
    if not ok:
        fail += 1
    rows.append((code, cat, desc, "通过" if ok else "未通过", hits[0] if ok else "—", note))

print("=" * 78)
print("WordPocket 功能实现核对（文档 → 源码证据）")
print("=" * 78)
print("%-5s %-10s %-34s %-6s %s" % ("编号", "分类", "功能", "结果", "首个证据位置"))
print("-" * 78)
for code, cat, desc, status, loc, note in rows:
    print("%-5s %-10s %-34s %-6s %s" % (code, cat, desc, status, loc))

print()
print("功能点合计 %d 项，通过 %d 项，未通过 %d 项" % (len(rows), len(rows) - fail, fail))

print()
print("=" * 78)
print("一致性检查")
print("=" * 78)
if problems:
    seen = set()
    for kind, msg in problems:
        if msg in seen:
            continue
        seen.add(msg)
        print("[%s] %s" % (kind, msg))
    print()
    print("问题合计 %d 条" % len(seen))
else:
    print("selector / 协议方法 / 成员引用 / 导航目标 / 工程收录：全部闭合")

# 写 Markdown 核对表
md = ["# 功能实现核对表", "",
      "> 由 `tools/audit.py` 自动生成：把报告中的每条功能声明回到源码定位实现证据。", "",
      "| 编号 | 分类 | 功能 | 结果 | 证据位置 | 说明 |",
      "|---|---|---|---|---|---|"]
for code, cat, desc, status, loc, note in rows:
    md.append("| %s | %s | %s | %s | %s | %s |" % (code, cat, desc, status, loc, note))
md.append("")
md.append("**合计 %d 项，通过 %d 项。**" % (len(rows), len(rows) - fail))
md.append("")
md.append("## 一致性检查")
md.append("")
if problems:
    for kind, msg in sorted(set(problems)):
        md.append("- `[%s]` %s" % (kind, msg))
else:
    md.append("selector / 协议方法 / 成员引用 / 导航目标 / 工程收录：全部闭合。")

out = os.path.join(ROOT, "docs", "功能实现核对表.md")
io.open(out, "w", encoding="utf-8", newline="\n").write("\n".join(md) + "\n")
print()
print("核对表已写入:", out)

sys.exit(1 if (fail or problems) else 0)
