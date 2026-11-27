//
//  SettingsStore.swift
//  随身记单词
//
//  偏好设置：每日学习目标、自动发音、默认词库分类。
//  使用 UserDefaults 存储，保证「我的-设置」静态表视图的状态在重启后还原。
//

import Foundation

final class SettingsStore {

    static let shared = SettingsStore()

    private enum Key {
        static let dailyGoal = "WordPocket.settings.dailyGoal"
        static let autoPlay = "WordPocket.settings.autoPlay"
        static let category = "WordPocket.settings.category"
        static let loopCount = "WordPocket.settings.loopCount"
    }

    private let defaults = UserDefaults.standard

    var dailyGoal: Int {
        didSet {
            // 先钳制到合法区间，再统一落盘（在 didSet 内赋值不会再次触发 didSet）
            let clamped = min(max(dailyGoal, AppConfig.minDailyGoal), AppConfig.maxDailyGoal)
            if clamped != dailyGoal {
                dailyGoal = clamped
            }
            defaults.set(dailyGoal, forKey: Key.dailyGoal)
            UserStore.shared.updateDailyGoal(dailyGoal)
        }
    }

    var autoPlay: Bool {
        didSet { defaults.set(autoPlay, forKey: Key.autoPlay) }
    }

    var preferredCategory: String {
        didSet { defaults.set(preferredCategory, forKey: Key.category) }
    }

    /// 循环朗读次数
    var loopCount: Int {
        didSet { defaults.set(loopCount, forKey: Key.loopCount) }
    }

    private init() {
        let storedGoal = defaults.integer(forKey: Key.dailyGoal)
        dailyGoal = storedGoal == 0 ? AppConfig.defaultDailyGoal : storedGoal

        if defaults.object(forKey: Key.autoPlay) == nil {
            autoPlay = true
        } else {
            autoPlay = defaults.bool(forKey: Key.autoPlay)
        }

        preferredCategory = defaults.string(forKey: Key.category) ?? WordCategory.cet4.rawValue

        let storedLoop = defaults.integer(forKey: Key.loopCount)
        loopCount = storedLoop == 0 ? 2 : storedLoop
    }

    func bootstrapIfNeeded() {
        // 确保访问过一次，默认值写入 UserDefaults
        if defaults.object(forKey: Key.dailyGoal) == nil {
            defaults.set(dailyGoal, forKey: Key.dailyGoal)
        }
        if defaults.object(forKey: Key.loopCount) == nil {
            defaults.set(loopCount, forKey: Key.loopCount)
        }
    }

    func reset() {
        dailyGoal = AppConfig.defaultDailyGoal
        autoPlay = true
        preferredCategory = WordCategory.cet4.rawValue
        loopCount = 2
    }
}
