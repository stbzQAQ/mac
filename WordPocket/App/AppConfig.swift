//
//  AppConfig.swift
//  随身记单词
//
//  全局配置常量。所有魔法数字集中在此，方便答辩演示与后期维护。
//

import Foundation
import UIKit

struct AppConfig {

    // MARK: - 应用信息

    static let appName = "随身记单词"
    static let version = "1.0.0"
    static let build = "20261101"

    // MARK: - 账号

    /// 预置的系统管理员账号（首次启动写入本地用户表）
    static let adminAccount = "admin"
    static let adminPassword = "admin123"

    // MARK: - 学习

    static let defaultDailyGoal = 20
    static let minDailyGoal = 5
    static let maxDailyGoal = 100

    /// 艾宾浩斯复习间隔（天），下标即复习阶段 stage
    static let reviewIntervals: [Int] = [1, 2, 4, 7, 15, 30]

    /// 连续打卡达到该天数时给出鼓励文案
    static let encourageStreak = 7

    // MARK: - 网络

    /// 公开免费词典接口，传入单词返回 JSON 数组
    static let dictionaryAPI = "https://api.dictionaryapi.dev/api/v2/entries/en/"

    /// 单词查询超时时间（秒）
    static let requestTimeout: TimeInterval = 15

    // MARK: - 本地存储

    static let storageDirectory = "WordPocket"
    static let wordsFileName = "words.json"
    static let usersFileName = "users.json"
    static let recordsFileName = "study_records.json"
    static let chatFileName = "chat_messages.json"
}
