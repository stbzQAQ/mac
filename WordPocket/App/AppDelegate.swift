//
//  AppDelegate.swift
//  随身记单词
//
//  应用入口：初始化本地数据、构建根控制器、处理应用生命周期事件。
//

import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: LaunchOptionsDictionary?) -> Bool {

        // 0. 界面自动化测试专用：带 -uitest-reset 启动时清空本地数据，保证每个用例从干净状态开始
        if ProcessInfo.processInfo.arguments.contains("-uitest-reset") {
            try? FileManager.default.removeItem(at: Storage.rootDirectory)
            if let bundleID = Bundle.main.bundleIdentifier {
                UserDefaults.standard.removePersistentDomain(forName: bundleID)
            }
            UIView.setAnimationsEnabled(false)
        }

        // 1. 首次启动时准备种子数据与管理员账号
        WordStore.shared.bootstrapIfNeeded()
        UserStore.shared.bootstrapIfNeeded()
        SettingsStore.shared.bootstrapIfNeeded()
        StudyStore.shared.bootstrapIfNeeded()

        // 界面测试专用：带 -uitest-stress 启动时额外生成 300 条单词，验证 200 条以上的滚动性能
        if ProcessInfo.processInfo.arguments.contains("-uitest-stress") {
            WordStore.shared.generateStressTestWords(count: 300)
        }

        // 2. 构建窗口
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.backgroundColor = Theme.background
        self.window = window

        // 3. 已登录直接进入主框架，否则进入登录流程
        if UserStore.shared.currentUser != nil {
            window.rootViewController = RootTabBarController()
        } else {
            window.rootViewController = AppRouter.makeLoginFlow()
        }
        window.makeKeyAndVisible()
        return true
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        // 退到后台时立刻落盘，防止数据丢失
        WordStore.shared.flush()
        StudyStore.shared.flush()
    }

    func applicationWillTerminate(_ application: UIApplication) {
        WordStore.shared.flush()
        StudyStore.shared.flush()
    }
}

// MARK: - 路由

/// 根控制器切换统一出口，避免各页面到处操作 AppDelegate.window
enum AppRouter {

    /// 登录流程（登录 → 注册 / 找回密码）
    static func makeLoginFlow() -> UIViewController {
        let login = LoginViewController()
        let nav = UINavigationController(rootViewController: login)
        nav.navigationBar.barTintColor = Theme.primary
        nav.navigationBar.tintColor = UIColor.white
        let titleAttributes: AttributeDictionary = [
            TextAttribute.foregroundColor: UIColor.white,
            TextAttribute.font: UIFont.boldSystemFont(ofSize: 17)
        ]
        nav.navigationBar.titleTextAttributes = titleAttributes
        return nav
    }

    /// 登录成功 / 退出登录后切换根控制器
    static func setRoot(_ viewController: UIViewController, animated: Bool = true) {
        guard let window = UIApplication.shared.delegate?.window ?? nil else { return }
        guard animated else {
            window.rootViewController = viewController
            return
        }
        UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve, animations: {
            window.rootViewController = viewController
        }, completion: nil)
    }

    static func showMain() {
        setRoot(RootTabBarController())
    }

    static func showLogin() {
        setRoot(makeLoginFlow())
    }
}
