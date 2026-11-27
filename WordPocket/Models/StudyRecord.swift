//
//  StudyRecord.swift
//  随身记单词
//
//  每日学习记录：用于打卡、连续天数、近 7 天趋势图与学习统计。
//

import Foundation

final class StudyRecord {

    /// yyyy-MM-dd
    var dayKey: String
    var learnedCount: Int
    var masteredCount: Int
    var wrongCount: Int
    var checkedIn: Bool
    /// 当日学习总时长（秒），由学习页计时累加
    var duration: TimeInterval

    init(dayKey: String) {
        self.dayKey = dayKey
        self.learnedCount = 0
        self.masteredCount = 0
        self.wrongCount = 0
        self.checkedIn = false
        self.duration = 0
    }

    init?(dictionary: [String: Any]) {
        guard let dayKey = dictionary["dayKey"] as? String, !dayKey.isEmpty else { return nil }
        self.dayKey = dayKey
        self.learnedCount = (dictionary["learnedCount"] as? Int) ?? 0
        self.masteredCount = (dictionary["masteredCount"] as? Int) ?? 0
        self.wrongCount = (dictionary["wrongCount"] as? Int) ?? 0
        self.checkedIn = (dictionary["checkedIn"] as? Bool) ?? false
        self.duration = (dictionary["duration"] as? Double) ?? 0
    }

    func toDictionary() -> [String: Any] {
        return [
            "dayKey": dayKey,
            "learnedCount": learnedCount,
            "masteredCount": masteredCount,
            "wrongCount": wrongCount,
            "checkedIn": checkedIn,
            "duration": duration
        ]
    }

    var date: Date {
        return Date.from(dayKey: dayKey) ?? Date()
    }
}
