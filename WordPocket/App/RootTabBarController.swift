//
//  RootTabBarController.swift
//  随身记单词
//
//  根框架：UITabBarController + 3 个主 Tab（今日学习 / 全部词库 / 我的），
//  每个 Tab 内嵌 UINavigationController，用于树形层级跳转。
//

import UIKit

class RootTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupAppearance()
        setupTabs()
    }

    // MARK: - 外观

    private func setupAppearance() {
        tabBar.tintColor = Theme.primary
        tabBar.isTranslucent = false
        tabBar.barTintColor = UIColor.white
        if #available(iOS 10.0, *) {
            tabBar.unselectedItemTintColor = Theme.textSecondary
        }
    }

    // MARK: - Tab 装配

    private func setupTabs() {
        let today = makeNav(root: TodayStudyViewController(),
                            title: "今日学习",
                            icon: "📖",
                            tag: 0)
        let library = makeNav(root: WordListViewController(),
                              title: "全部词库",
                              icon: "📚",
                              tag: 1)
        let mine = makeNav(root: MineViewController(),
                           title: "我的",
                           icon: "👤",
                           tag: 2)

        viewControllers = [today, library, mine]
        selectedIndex = 0
    }

    private func makeNav(root: UIViewController, title: String, icon: String, tag: Int) -> UINavigationController {
        let nav = UINavigationController(rootViewController: root)
        let image = IconFactory.image(with: icon, size: CGSize(width: 26, height: 26))
        nav.tabBarItem = UITabBarItem(title: title, image: image, tag: tag)
        nav.navigationBar.barTintColor = UIColor.white
        nav.navigationBar.tintColor = Theme.primary
        nav.navigationBar.isTranslucent = false
        let titleAttributes: AttributeDictionary = [
            TextAttribute.foregroundColor: Theme.textPrimary,
            TextAttribute.font: UIFont.boldSystemFont(ofSize: 17)
        ]
        nav.navigationBar.titleTextAttributes = titleAttributes
        return nav
    }
}
