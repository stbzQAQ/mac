//
//  Word.swift
//  随身记单词
//
//  单词模型：包含拼写、音标、释义、难度星级、分类、掌握状态与艾宾浩斯复习字段。
//  解析采用「宽容模式」——单个字段缺失或类型不符时回退默认值，整条记录仅在
//  拼写为空时丢弃，保证导入外部词库不会因脏数据崩溃。
//

import UIKit

/// 难度星级
enum WordLevel: Int {
    case easy = 1
    case medium = 2
    case hard = 3

    var title: String {
        switch self {
        case .easy:   return "简单"
        case .medium: return "中等"
        case .hard:   return "困难"
        }
    }

    var color: UIColor {
        switch self {
        case .easy:   return Theme.success
        case .medium: return Theme.accent
        case .hard:   return Theme.danger
        }
    }
}

/// 词库分类
enum WordCategory: String {
    case cet4 = "四级核心"
    case cet6 = "六级进阶"
    case ielts = "雅思高频"
    case daily = "日常口语"

    static let all: [WordCategory] = [.cet4, .cet6, .ielts, .daily]

    static var allTitles: [String] {
        return all.map { $0.rawValue }
    }

    /// 中文名映射（导入外部 JSON 时可能给出中文分类）
    static func normalize(_ raw: String) -> String {
        for category in all where category.rawValue == raw {
            return category.rawValue
        }
        return WordCategory.daily.rawValue
    }
}

/// 词库列表筛选条件
enum WordFilter: Int {
    case all = 0
    case due = 1
    case mastered = 2

    var title: String {
        switch self {
        case .all:      return "全部"
        case .due:      return "待复习"
        case .mastered: return "已掌握"
        }
    }
}

final class Word {

    // MARK: - 存储字段

    var id: String
    var spelling: String
    var phonetic: String
    var meaning: String
    var example: String
    /// 1 ~ 3 星
    var level: Int
    var category: String
    var createdAt: TimeInterval
    var isMastered: Bool
    var wrongCount: Int
    /// 艾宾浩斯复习阶段，对应 AppConfig.reviewIntervals 下标
    var stage: Int
    /// 下次复习时间戳
    var nextReview: TimeInterval
    /// 错题原因：完全遗忘 / 部分遗忘 / 忘记中文词义，空串表示未加入错题本
    var wrongReason: String

    // MARK: - 初始化

    init(spelling: String,
         phonetic: String = "",
         meaning: String,
         example: String = "",
         level: Int = 1,
         category: String = WordCategory.daily.rawValue,
         isMastered: Bool = false) {
        self.id = UUID().uuidString
        self.spelling = spelling
        self.phonetic = phonetic
        self.meaning = meaning
        self.example = example
        self.level = min(max(level, 1), 3)
        self.category = WordCategory.normalize(category)
        self.createdAt = Date().timeIntervalSince1970
        self.isMastered = isMastered
        self.wrongCount = 0
        self.stage = 0
        self.nextReview = Date().timeIntervalSince1970
        self.wrongReason = ""
    }

    /// 从 JSON 字典构造（字段缺失容错）
    init?(dictionary: [String: Any]) {
        guard let rawSpelling = dictionary["spelling"] as? String else { return nil }
        let spelling = rawSpelling.trimmed()
        guard !spelling.isEmpty else { return nil }

        self.id = (dictionary["id"] as? String) ?? UUID().uuidString
        self.spelling = spelling
        self.phonetic = (dictionary["phonetic"] as? String) ?? ""
        self.meaning = (dictionary["meaning"] as? String) ?? "暂无释义"
        self.example = (dictionary["example"] as? String) ?? ""

        let rawLevel: Int
        if let level = dictionary["level"] as? Int {
            rawLevel = level
        } else if let levelText = dictionary["level"] as? String, let level = Int(levelText) {
            rawLevel = level
        } else {
            rawLevel = 1
        }
        self.level = min(max(rawLevel, 1), 3)

        self.category = WordCategory.normalize((dictionary["category"] as? String) ?? WordCategory.daily.rawValue)

        if let created = dictionary["createdAt"] as? Double {
            self.createdAt = created
        } else if let createdNumber = dictionary["createdAt"] as? NSNumber {
            self.createdAt = createdNumber.doubleValue
        } else {
            self.createdAt = Date().timeIntervalSince1970
        }

        self.isMastered = (dictionary["mastered"] as? Bool) ?? false
        self.wrongCount = (dictionary["wrongCount"] as? Int) ?? 0
        self.stage = min(max((dictionary["stage"] as? Int) ?? 0, 0), AppConfig.reviewIntervals.count - 1)

        if let next = dictionary["nextReview"] as? Double {
            self.nextReview = next
        } else if let nextNumber = dictionary["nextReview"] as? NSNumber {
            self.nextReview = nextNumber.doubleValue
        } else {
            self.nextReview = Date().timeIntervalSince1970
        }

        self.wrongReason = (dictionary["wrongReason"] as? String) ?? ""
    }

    // MARK: - 序列化

    func toDictionary() -> [String: Any] {
        return [
            "id": id,
            "spelling": spelling,
            "phonetic": phonetic,
            "meaning": meaning,
            "example": example,
            "level": level,
            "category": category,
            "createdAt": createdAt,
            "mastered": isMastered,
            "wrongCount": wrongCount,
            "stage": stage,
            "nextReview": nextReview,
            "wrongReason": wrongReason
        ]
    }

    // MARK: - 计算属性

    var levelType: WordLevel {
        return WordLevel(rawValue: level) ?? .easy
    }

    var nextReviewDate: Date {
        return Date(timeIntervalSince1970: nextReview)
    }

    /// 是否到期需要复习
    var isDue: Bool {
        if isMastered { return false }
        return nextReviewDate.days(from: Date()) <= 0
    }

    /// 距离下次复习的天数描述
    var reviewDescription: String {
        if isMastered { return "已掌握" }
        let days = nextReviewDate.days(from: Date())
        if days <= 0 { return "今天复习" }
        return "\(days) 天后复习"
    }

    /// 进入下一复习阶段（艾宾浩斯：1 → 2 → 4 → 7 → 15 → 30 天）
    func advanceReviewStage() {
        if stage < AppConfig.reviewIntervals.count - 1 {
            stage += 1
        }
        let days = AppConfig.reviewIntervals[stage]
        nextReview = Date().addingTimeInterval(TimeInterval(days * 24 * 60 * 60)).timeIntervalSince1970
    }

    /// 答错后重置复习进度，并计入错题
    func resetReviewStage(reason: String) {
        stage = 0
        isMastered = false
        wrongCount += 1
        if !reason.isEmpty {
            wrongReason = reason
        }
        nextReview = Date().timeIntervalSince1970
    }
}
