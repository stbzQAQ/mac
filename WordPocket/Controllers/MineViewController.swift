//
//  MineViewController.swift
//  随身记单词
//
//  我的：
//  - 用户信息卡（头像、角色、每日目标）
//  - 数据概览（词库量、已掌握、错题、连续打卡）
//  - 入口：设置（静态表视图）、学习统计、错题本、关于
//

import UIKit

final class MineViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let avatarView = UIImageView()
    private let nameLabel = UILabel()
    private let roleLabel = UILabel()
    private let goalLabel = UILabel()

    private let summaryCard = UIView()
    private let menuCard = UIView()

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "我的"
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    // MARK: - UI

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 14
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        contentStack.addArrangedSubview(makeProfileCard())
        contentStack.addArrangedSubview(makeSummaryCard())
        contentStack.addArrangedSubview(makeMenuCard())

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])
    }

    private func makeProfileCard() -> UIView {
        let card = UIView()
        Theme.applyCardStyle(to: card)

        avatarView.layer.cornerRadius = 28
        avatarView.layer.masksToBounds = true
        avatarView.contentMode = .scaleAspectFill
        avatarView.translatesAutoresizingMaskIntoConstraints = false
        avatarView.widthAnchor.constraint(equalToConstant: 56).isActive = true
        avatarView.heightAnchor.constraint(equalToConstant: 56).isActive = true

        nameLabel.font = UIFont.boldSystemFont(ofSize: 19)
        nameLabel.textColor = Theme.textPrimary

        roleLabel.font = Theme.bodyFont(12)
        roleLabel.textColor = Theme.textSecondary

        goalLabel.font = Theme.bodyFont(12)
        goalLabel.textColor = Theme.primary

        let textStack = UIStackView(arrangedSubviews: [nameLabel, roleLabel, goalLabel])
        textStack.axis = .vertical
        textStack.spacing = 3

        let row = UIStackView(arrangedSubviews: [avatarView, textStack])
        row.axis = .horizontal
        row.spacing = 14
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            row.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -18),
            row.topAnchor.constraint(equalTo: card.topAnchor, constant: 18),
            row.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])
        return card
    }

    private func makeSummaryCard() -> UIView {
        Theme.applyCardStyle(to: summaryCard)
        return summaryCard
    }

    private func makeMenuCard() -> UIView {
        Theme.applyCardStyle(to: menuCard)
        return menuCard
    }

    // MARK: - 数据渲染

    private func refresh() {
        let user = UserStore.shared.currentUser
        let name = user?.username ?? "未登录"
        nameLabel.text = name
        avatarView.image = IconFactory.avatar(with: name.firstLetter)
        roleLabel.text = (user?.roleType.title ?? "游客") + " · 注册于 " + registerDateText(user)
        goalLabel.text = "每日目标 \(SettingsStore.shared.dailyGoal) 个单词"

        rebuildSummary()
        rebuildMenu()
    }

    private func registerDateText(_ user: User?) -> String {
        guard let created = user?.createdAt else { return "—" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date(timeIntervalSince1970: created))
    }

    private func rebuildSummary() {
        summaryCard.subviews.forEach { $0.removeFromSuperview() }

        let items: [(String, String, UIColor)] = [
            ("词库总量", "\(WordStore.shared.count)", Theme.primary),
            ("已掌握", "\(WordStore.shared.masteredCount)", Theme.success),
            ("错题本", "\(WordStore.shared.wrongCount)", Theme.danger),
            ("连续打卡", "\(StudyStore.shared.streak()) 天", Theme.accent)
        ]

        var columnViews: [UIView] = []
        for item in items {
            let value = UILabel()
            value.text = item.1
            value.font = UIFont.boldSystemFont(ofSize: 20)
            value.textColor = item.2
            value.textAlignment = .center

            let title = UILabel()
            title.text = item.0
            title.font = Theme.bodyFont(11)
            title.textColor = Theme.textSecondary
            title.textAlignment = .center

            let column = UIStackView(arrangedSubviews: [value, title])
            column.axis = .vertical
            column.spacing = 4
            column.alignment = .fill
            columnViews.append(column)
        }

        let row = UIStackView(arrangedSubviews: columnViews)
        row.axis = .horizontal
        row.spacing = 8
        row.distribution = .fillEqually
        row.translatesAutoresizingMaskIntoConstraints = false
        summaryCard.addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -12),
            row.topAnchor.constraint(equalTo: summaryCard.topAnchor, constant: 16),
            row.bottomAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: -16)
        ])
    }

    private func rebuildMenu() {
        menuCard.subviews.forEach { $0.removeFromSuperview() }

        let entries: [(String, String, Selector)] = [
            ("⚙️", "我的设置", #selector(settingsTapped)),
            ("📈", "学习统计与 7 天趋势", #selector(statsTapped)),
            ("📕", "错题本", #selector(wrongBookTapped))
        ]

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 0
        stack.translatesAutoresizingMaskIntoConstraints = false

        for (index, entry) in entries.enumerated() {
            stack.addArrangedSubview(makeMenuRow(icon: entry.0, title: entry.1, action: entry.2))
            if index < entries.count - 1 {
                let line = UIView()
                line.backgroundColor = Theme.separator
                line.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
                stack.addArrangedSubview(line)
            }
        }

        // 退出登录
        let logout = makeMenuRow(icon: "🚪", title: "退出登录", action: #selector(logoutTapped))
        stack.addArrangedSubview(logout)

        menuCard.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: menuCard.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: menuCard.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: menuCard.topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: menuCard.bottomAnchor, constant: -6)
        ])
    }

    private func makeMenuRow(icon: String, title: String, action: Selector) -> UIView {
        let iconLabel = UILabel()
        iconLabel.text = icon
        iconLabel.font = UIFont.systemFont(ofSize: 18)
        iconLabel.setContentHuggingPriority(LayoutPriorityCompat.required, for: .horizontal)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = Theme.bodyFont(15)
        titleLabel.textColor = Theme.textPrimary

        let arrow = UILabel()
        arrow.text = "›"
        arrow.font = UIFont.systemFont(ofSize: 20)
        arrow.textColor = Theme.textSecondary

        let row = UIStackView(arrangedSubviews: [iconLabel, titleLabel, UIView(), arrow])
        row.axis = .horizontal
        row.spacing = 10
        row.alignment = .center
        row.isLayoutMarginsRelativeArrangement = true
        row.layoutMargins = UIEdgeInsets(top: 14, left: 0, bottom: 14, right: 0)

        let button = UIButton(type: .custom)
        button.accessibilityLabel = title     // 整行是一个按钮，VoiceOver 和界面测试按标题找到它
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: action, for: .touchUpInside)
        row.addSubview(button)
        NSLayoutConstraint.activate([
            button.leadingAnchor.constraint(equalTo: row.leadingAnchor),
            button.trailingAnchor.constraint(equalTo: row.trailingAnchor),
            button.topAnchor.constraint(equalTo: row.topAnchor),
            button.bottomAnchor.constraint(equalTo: row.bottomAnchor)
        ])
        return row
    }

    // MARK: - 事件

    @objc private func settingsTapped() {
        navigationController?.pushViewController(SettingsViewController.instantiate(), animated: true)
    }

    @objc private func statsTapped() {
        navigationController?.pushViewController(StatsViewController(), animated: true)
    }

    @objc private func wrongBookTapped() {
        navigationController?.pushViewController(WrongBookViewController(), animated: true)
    }

    @objc private func logoutTapped() {
        showConfirm(title: "退出登录", message: "退出后学习数据仍保留在本机，确认退出？", destructive: true) {
            UserStore.shared.logout()
            AppRouter.showLogin()
        }
    }
}
