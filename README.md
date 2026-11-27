# 随身记单词 WordPocket

2026 秋《移动平台应用开发》期末大作业 —— iOS 单词学习 App

- 语言：**Swift 3.0 语法**（`SWIFT_VERSION = 3.0`）
- UI：**原生 UIKit，纯代码布局**，无 Storyboard 业务界面、无第三方库
- 最低系统：**iOS 10.0**（Xcode 8.3.1 实测环境，iPhone 7 Plus / iOS 10.2 模拟器）
- 架构：**MVC + 单例仓库分层**

---

## 一、在模拟器上跑起来（3 步）

1. 双击打开 `WordPocket.xcodeproj`
2. 顶部 Scheme 选 `WordPocket`，模拟器选 **iPhone 7 Plus**（或任意 iPhone 机型）
3. 按 `⌘R` 运行

> 首次运行会自动写入 24 条种子词库与管理员账号，无需任何配置。
> 若 Xcode 提示 "Convert to current Swift syntax"，**选择 Cancel / 保持 Swift 3.0**。

### 登录账号

| 角色 | 用户名 | 密码 |
|---|---|---|
| 系统管理员 | `admin` | `admin123` |
| 普通用户 | 自己注册 | 自己设置 |

### 单元测试

`⌘U` 运行 `WordPocketTests`，覆盖数据解析容错、艾宾浩斯复习、筛选搜索、账号校验、JSON 存储等 20 个用例。

也可以在终端一键完成「编译 + 测试」：

```bash
chmod +x tools/verify_on_mac.sh
./tools/verify_on_mac.sh            # 默认 iPhone 7 Plus
./tools/verify_on_mac.sh "iPhone 7" # 指定模拟器
```

### 功能实现核对

```bash
python tools/audit.py
```

把文档声称的 39 项功能逐条回到源码定位证据，并检查 selector、协议方法、成员引用、
导航目标、工程收录五类一致性；结果同时写入 `docs/功能实现核对表.md`。

---

## 二、目录结构

```
WordPocket/
├── WordPocket.xcodeproj          # 工程文件（含共享 Scheme）
├── WordPocket/
│   ├── Info.plist
│   ├── Base.lproj/
│   │   └── LaunchScreen.storyboard
│   ├── App/                      # 应用骨架
│   │   ├── AppDelegate.swift      # 启动、生命周期、根控制器路由
│   │   ├── RootTabBarController.swift
│   │   ├── AppConfig.swift        # 全局常量
│   │   ├── Theme.swift            # 视觉规范
│   │   ├── Extensions.swift       # 通用扩展
│   │   └── Compat.swift           # Swift 3 / 4 / 5 语法兼容层
│   ├── Models/                   # 数据模型
│   │   ├── Word.swift
│   │   ├── User.swift
│   │   └── StudyRecord.swift
│   ├── Store/                    # 数据仓库（MVC 的 Model 层）
│   │   ├── Storage.swift          # JSON 文件读写
│   │   ├── WordStore.swift        # 词库：增删改查 / 分组 / 导入导出
│   │   ├── UserStore.swift        # 账号：登录注册找回密码
│   │   ├── StudyStore.swift       # 学习记录 / 打卡 / 趋势
│   │   └── SettingsStore.swift    # 偏好设置
│   ├── Services/                 # 系统能力封装
│   │   ├── DictionaryService.swift # URLSession + NSURLSessionDataDelegate
│   │   └── AudioService.swift      # AVFoundation 语音朗读
│   ├── Views/                    # 自定义视图
│   │   ├── WordCardCell.swift
│   │   ├── StarRatingView.swift
│   │   ├── BarChartView.swift
│   │   └── IconFactory.swift
│   └── Controllers/              # 13 个页面控制器
│       ├── LoginViewController.swift
│       ├── RegisterViewController.swift
│       ├── ForgotPasswordViewController.swift
│       ├── TodayStudyViewController.swift
│       ├── WordListViewController.swift
│       ├── WordDetailViewController.swift
│       ├── AddWordViewController.swift
│       ├── CheckInViewController.swift
│       ├── MineViewController.swift
│       ├── SettingsViewController.swift
│       ├── StatsViewController.swift
│       ├── WrongBookViewController.swift
│       └── AboutViewController.swift
├── WordPocketTests/
│   └── WordPocketTests.swift
├── docs/                          # 全流程文档
└── tools/                         # 工程生成与自检脚本（可选，不参与编译）
```

---

## 三、必做功能点对照

| 题目要求 | 实现位置 |
|---|---|
| 管理员 / 普通用户登录 | `UserStore.login` + `LoginViewController` |
| 用户注册 | `UserStore.register` + `RegisterViewController` |
| 密码找回 | `UserStore.resetPassword` + `ForgotPasswordViewController` |
| 静态表视图（3 个固定分组） | `SettingsViewController`（学习偏好 / 数据管理 / 系统信息） |
| 动态表视图（增删 / 左滑 / 行高自适应 / 复用） | `WordListViewController` + `WordCardCell` |
| UILabel 展示拼写释义音标 | `WordCardCell`、`TodayStudyViewController` |
| UIImageView 星级标识 | `StarRatingView`（Core Graphics 绘制五角星） |
| UIButton 卡片翻转 / 标记掌握 | `TodayStudyViewController.flipTapped / knowTapped` |
| UISlider 每日目标实时回显 | `TodayStudyViewController.goalChanged`、`SettingsViewController.goalChanged` |
| UISegmentedControl 分类切换 | `WordListViewController`（全部/待复习/已掌握） |
| UISearchBar 实时搜索 | `WordListViewController` + `UISearchBarDelegate` |
| UIActivityIndicatorView 加载动画 | `AddWordViewController`、`LoginViewController` |
| UIAlertController 异常处理 | 无网络 / 重复添加 / 删除确认 / 错误原因选择 |
| UITabBarController 根框架 | `RootTabBarController`（今日学习 / 全部词库 / 我的） |
| UINavigationController 层级跳转 | 单词详情、学习统计、错题本、设置、关于 |
| 模态跳转 + dismiss | `AddWordViewController`、`CheckInViewController` |
| UITableViewDelegate / DataSource | `WordListViewController`、`WrongBookViewController` |
| NSURLSessionDataDelegate | `DictionaryService` |
| UISearchBarDelegate | `WordListViewController` |
| 本地存储、断网可用 | `Storage` + 4 个 Store，全部 JSON 落盘 |

## 四、选做功能点对照

| 选做项 | 难度 | 实现位置 |
|---|---|---|
| A-Z 侧边索引分节 | 入门 | `WordListViewController.sectionIndexTitles` |
| AVFoundation 原声朗读 + 循环 | 入门 | `AudioService`（AVSpeechSynthesizer，循环次数可配） |
| 公开词典 API GET 请求 | 入门 | `DictionaryService`（dictionaryapi.dev） |
| 三类网络场景 + 防内存泄漏 | 入门 | 正常 / 弱网 loading / 断网降级手动；`deinit` 取消请求 |
| JSON 导出备份 + 字段缺失兼容 | 入门 | `WordStore.exportJSON / importJSON`、`Word(dictionary:)` 容错 |
| 错题本（三种错误原因） | 入门 | `WrongBookViewController` + `StudyStore.markWrong` |
| 艾宾浩斯智能复习 | 中级 | `Word.advanceReviewStage`（1/2/4/7/15/30 天） |
| 近 7 天学习趋势图 | 中级 | `BarChartView`（Core Graphics 自绘） |
| 词库分布可视化 | 中级 | `StatsViewController` |

---

## 五、关键设计说明

### 1. 数据流（MVC）

```
ViewController  ←→  Store（单例仓库）  ←→  Storage（JSON 文件）
       ↓
    Model（Word / User / StudyRecord）
```

- 控制器**不直接读写文件**，所有持久化收敛在 Store 层，方便替换为服务器存储。
- 每次写操作立即落盘（原子写），配合 `applicationDidEnterBackground` 兜底，
  杀进程或断网都不会丢数据。

### 2. 单元格复用与性能

- `WordCardCell` 统一 `reuseIdentifier`，`prepareForReuse` 清空文本与标签状态。
- 行高 `UITableViewAutomaticDimension` + `estimatedRowHeight = 88`，避免一次性计算全部行高。
- 词库 200+ 条时仅渲染可视区域内的 cell，滚动无卡顿（可在设置页用
  `WordStore.generateStressTestWords(count:)` 压测）。

### 3. 网络层防内存泄漏

```swift
deinit {
    DictionaryService.shared.cancel()   // 页面销毁时取消未完成请求
}
```

`DictionaryService` 在回调触发后立即把 `completion` 置 nil，并清空 `task` 引用，
避免「请求未完成就退出页面」导致的野指针与循环引用。

### 4. 解析容错

`Word(dictionary:)` 对每个字段做 `as?` 类型校验 + 默认值回退，仅在
`spelling` 缺失或为空时丢弃该条记录，因此导入任意来源的 JSON 都不会崩溃。

---

## 六、工程自检脚本（可选）

`tools/` 下的 Python 脚本用于工程维护，**不参与 Xcode 编译**：

```bash
python tools/gen_xcodeproj.py   # 按目录重新生成 project.pbxproj
python tools/gen_scheme.py      # 生成共享 Scheme
python tools/fix_scheme.py      # 回填 target ID
python tools/check_project.py   # 校验 pbxproj 完整性（ID 唯一 / 引用闭合 / 文件齐全）
python tools/check_swift.py     # Swift 结构体检（括号配平 / 遗留 API / 重复声明）
```

新增源文件后重跑 `gen_xcodeproj.py` 即可自动纳入工程。
