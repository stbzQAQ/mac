//
//  User.swift
//  随身记单词
//
//  用户模型：系统管理员与普通用户共用一套结构，用 role 区分。
//  密码使用 FNV-1a + 盐的摘要存储，避免明文落盘（演示级实现，生产环境应使用
//  Keychain + 加盐哈希）。
//

import Foundation

enum UserRole: String {
    case admin = "admin"
    case normal = "user"

    var title: String {
        return self == .admin ? "系统管理员" : "普通用户"
    }
}

final class User {

    var username: String
    var passwordDigest: String
    var role: String
    var createdAt: TimeInterval
    var dailyGoal: Int

    init(username: String, password: String, role: UserRole = .normal) {
        self.username = username
        self.passwordDigest = User.digest(password: password, username: username)
        self.role = role.rawValue
        self.createdAt = Date().timeIntervalSince1970
        self.dailyGoal = AppConfig.defaultDailyGoal
    }

    init?(dictionary: [String: Any]) {
        guard let username = (dictionary["username"] as? String)?.trimmed(), !username.isEmpty else {
            return nil
        }
        self.username = username
        self.passwordDigest = (dictionary["password"] as? String) ?? ""
        self.role = (dictionary["role"] as? String) ?? UserRole.normal.rawValue
        self.createdAt = (dictionary["createdAt"] as? Double) ?? Date().timeIntervalSince1970
        self.dailyGoal = (dictionary["dailyGoal"] as? Int) ?? AppConfig.defaultDailyGoal
    }

    func toDictionary() -> [String: Any] {
        return [
            "username": username,
            "password": passwordDigest,
            "role": role,
            "createdAt": createdAt,
            "dailyGoal": dailyGoal
        ]
    }

    var roleType: UserRole {
        return UserRole(rawValue: role) ?? .normal
    }

    var isAdmin: Bool {
        return roleType == .admin
    }

    func verify(password: String) -> Bool {
        return User.digest(password: password, username: username) == passwordDigest
    }

    // MARK: - 摘要

    /// FNV-1a 64 位摘要（带用户名盐），非加密用途，仅避免明文存储
    static func digest(password: String, username: String) -> String {
        let salted = "\(username.lowercased())::\(password)"
        var hash: UInt64 = 14695981039346656037
        for byte in salted.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 1099511628211
        }
        return String(hash, radix: 16)
    }
}
