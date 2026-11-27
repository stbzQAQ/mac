//
//  StudyStore.swift
//  随身记单词
//
//  学习数据仓库：按天记录学习量、打卡状态与学习时长，
//  并提供连续打卡天数、近 7 天趋势等统计能力（支撑选做「图表可视化」）。
//

import Foundation

final class StudyStore {

    static let shared = StudyStore()

    private(set) var records: [String: StudyRecord] = [:]
    private let fileName = AppConfig.recordsFileName

    private init() {
        load()
    }

    func bootstrapIfNeeded() {
        _ = todayRecord()
        save()
    }

    // MARK: - 读写

    private func load() {
        let list = Storage.readArray(fileName: fileName).flatMap { StudyRecord(dictionary: $0) }
        var map: [String: StudyRecord] = [:]
        for record in list {
            map[record.dayKey] = record
        }
        records = map
    }

    func flush() {
        save()
    }

    private func save() {
        _ = Storage.writeArray(records.values.map { $0.toDictionary() }, fileName: fileName)
    }

    // MARK: - 记录

    /// 今日记录（不存在则创建）
    func todayRecord() -> StudyRecord {
        return record(for: Date())
    }

    func record(for date: Date) -> StudyRecord {
        let key = date.dayKey
        if let record = records[key] {
            return record
        }
        let record = StudyRecord(dayKey: key)
        records[key] = record
        return record
    }

    func record(forDayKey key: String) -> StudyRecord? {
        return records[key]
    }

    /// 学会一个单词（掌握数由 markMastered 单独统计，此处不重复累加）
    /// advance = false 用于「不认识」：只计入今日学习量，不推进复习阶段
    /// （否则刚记错的词会被直接排到 2 天后，失去当天/次日复习的意义）
    func markLearned(_ word: Word, advance: Bool = true) {
        let record = todayRecord()
        record.learnedCount += 1
        if advance {
            word.advanceReviewStage()
        }
        WordStore.shared.update(word)
        save()
    }

    /// 标记掌握
    func markMastered(_ word: Word) {
        let wasMastered = word.isMastered
        WordStore.shared.toggleMastered(word)
        let record = todayRecord()
        if !wasMastered {
            // 首次掌握计入当日掌握数（WordStore 内部已清空 wrongReason，移出错题本）
            record.masteredCount += 1
        }
        save()
    }

    /// 记入错题本
    func markWrong(_ word: Word, reason: String) {
        word.resetReviewStage(reason: reason)
        WordStore.shared.update(word)
        let record = todayRecord()
        record.wrongCount += 1
        save()
    }

    /// 打卡；已打卡返回 false
    @discardableResult
    func checkIn() -> Bool {
        let record = todayRecord()
        guard !record.checkedIn else { return false }
        record.checkedIn = true
        save()
        return true
    }

    func addStudyDuration(_ seconds: TimeInterval) {
        guard seconds > 0 else { return }
        todayRecord().duration += seconds
    }

    // MARK: - 统计

    /// 连续打卡天数（从今天往前数）
    func streak() -> Int {
        var count = 0
        var date = Date()
        // 今天没打卡时，从昨天开始算，避免早上打开 App 显示 0 天
        if !(records[date.dayKey]?.checkedIn ?? false) {
            guard let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: date) else { return 0 }
            date = yesterday
        }
        while let record = records[date.dayKey], record.checkedIn {
            count += 1
            guard let previous = Calendar.current.date(byAdding: .day, value: -1, to: date) else { break }
            date = previous
        }
        return count
    }

    /// 近 N 天学习量趋势，(日期, 学习数)
    func trend(days: Int) -> [(day: String, count: Int)] {
        var result: [(day: String, count: Int)] = []
        let calendar = Calendar.current
        for offset in stride(from: days - 1, through: 0, by: -1) {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: Date()) else { continue }
            let key = date.dayKey
            let count = records[key]?.learnedCount ?? 0
            result.append((key, count))
        }
        return result
    }

    var totalLearned: Int {
        return records.values.reduce(0) { $0 + $1.learnedCount }
    }

    var totalDuration: TimeInterval {
        return records.values.reduce(0) { $0 + $1.duration }
    }

    var checkedInDays: Int {
        return records.values.filter { $0.checkedIn }.count
    }

    /// 本周（周一到周日）学习量
    func weeklyLearned() -> Int {
        let calendar = Calendar.current
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) else {
            return 0
        }
        return records.values.filter { $0.date >= weekStart }.reduce(0) { $0 + $1.learnedCount }
    }
}
