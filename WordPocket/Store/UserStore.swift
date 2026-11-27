//
//  UserStore.swift
//  随身记单词
//
//  用户仓库：登录、注册、找回密码、退出登录，以及管理员账号初始化。
//  用户表以 JSON 落盘，当前登录用户只把用户名写入 UserDefaults。
//

import Foundation

/// 登录 / 注册结果
enum AuthResult {
    case success(User)
    case failure(String)
}

final class UserStore {

    static let shared = UserStore()

    private(set) var users: [User] = []
    private(set) var currentUser: User?

    private let currentUserKey = "WordPocket.currentUsername"
    private let fileName = AppConfig.usersFileName

    private init() {
        load()
        restoreSession()
    }

    // MARK: - 初始化

    /// 首次启动写入系统管理员账号
    func bootstrapIfNeeded() {
        let fileURL = Storage.url(for: fileName)
        if !FileManager.default.fileExists(atPath: fileURL.path) {
            users = []
        }
        if !users.contains(where: { $0.username.lowercased() == AppConfig.adminAccount }) {
            let admin = User(username: AppConfig.adminAccount,
                             password: AppConfig.adminPassword,
                             role: .admin)
            users.append(admin)
            save()
        }
    }

    private func load() {
        users = Storage.readArray(fileName: fileName).flatMap { User(dictionary: $0) }
    }

    private func save() {
        _ = Storage.writeArray(users.map { $0.toDictionary() }, fileName: fileName)
    }

    private func restoreSession() {
        guard let username = UserDefaults.standard.string(forKey: currentUserKey) else { return }
        currentUser = users.first { $0.username == username }
    }

    private func persistSession() {
        if let user = currentUser {
            UserDefaults.standard.set(user.username, forKey: currentUserKey)
        } else {
            UserDefaults.standard.removeObject(forKey: currentUserKey)
        }
    }

    // MARK: - 登录注册

    func login(username: String, password: String) -> AuthResult {
        let name = username.trimmed()
        guard !name.isEmpty, !password.isEmpty else {
            return .failure("用户名和密码不能为空")
        }
        guard let user = users.first(where: { $0.username.lowercased() == name.lowercased() }) else {
            return .failure("该用户不存在，请先注册")
        }
        guard user.verify(password: password) else {
            return .failure("密码错误，请重新输入")
        }
        currentUser = user
        persistSession()
        SettingsStore.shared.dailyGoal = user.dailyGoal
        return .success(user)
    }

    func register(username: String, password: String, confirm: String) -> AuthResult {
        let name = username.trimmed()
        guard name.characterCount >= 3 && name.characterCount <= 16 else {
            return .failure("用户名长度需为 3 ~ 16 个字符")
        }
        guard password.characterCount >= 6 else {
            return .failure("密码至少 6 位")
        }
        guard password == confirm else {
            return .failure("两次输入的密码不一致")
        }
        guard !users.contains(where: { $0.username.lowercased() == name.lowercased() }) else {
            return .failure("用户名已被占用，请更换")
        }
        let user = User(username: name, password: password, role: .normal)
        user.dailyGoal = SettingsStore.shared.dailyGoal
        users.append(user)
        save()
        currentUser = user
        persistSession()
        return .success(user)
    }

    func resetPassword(username: String, newPassword: String, confirm: String) -> AuthResult {
        let name = username.trimmed()
        guard let user = users.first(where: { $0.username.lowercased() == name.lowercased() }) else {
            return .failure("该用户不存在")
        }
        guard newPassword.characterCount >= 6 else {
            return .failure("新密码至少 6 位")
        }
        guard newPassword == confirm else {
            return .failure("两次输入的密码不一致")
        }
        user.passwordDigest = User.digest(password: newPassword, username: user.username)
        save()
        return .success(user)
    }

    /// 管理员重置任意用户密码（设置页演示管理员权限）
    func adminReset(username: String, newPassword: String) -> Bool {
        guard let user = users.first(where: { $0.username.lowercased() == username.lowercased() }) else {
            return false
        }
        user.passwordDigest = User.digest(password: newPassword, username: user.username)
        save()
        return true
    }

    func logout() {
        currentUser = nil
        persistSession()
    }

    func updateDailyGoal(_ goal: Int) {
        guard let user = currentUser, user.dailyGoal != goal else { return }
        user.dailyGoal = goal
        save()
    }

    // MARK: - 统计

    var userCount: Int {
        return users.count
    }
}
