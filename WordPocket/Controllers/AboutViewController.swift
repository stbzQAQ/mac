//
//  AboutViewController.swift
//  随身记单词
//
//  关于页：课程信息、技术栈、功能清单与已知限制说明。
//

import UIKit

final class AboutViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "关于"
        setupUI()
    }

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 14
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        let logo = UILabel()
        logo.text = "📖"
        logo.font = UIFont.systemFont(ofSize: 52)
        logo.textAlignment = .center

        let name = UILabel()
        name.text = AppConfig.appName
        name.font = Theme.titleFont(22)
        name.textColor = Theme.textPrimary
        name.textAlignment = .center

        let version = UILabel()
        version.text = "版本 V\(AppConfig.version)（Build \(AppConfig.build)）"
        version.font = Theme.bodyFont(12)
        version.textColor = Theme.textSecondary
        version.textAlignment = .center

        contentStack.addArrangedSubview(logo)
        contentStack.addArrangedSubview(name)
        contentStack.addArrangedSubview(version)
        contentStack.addArrangedSubview(makeCard(title: "技术与架构", lines: [
            "语言：Swift 3.0 语法",
            "UI：原生 UIKit，纯代码布局（Auto Layout）",
            "架构：MVC + 单例仓库分层",
            "存储：沙盒 JSON 文件 + UserDefaults",
            "网络：URLSession + NSURLSessionDataDelegate",
            "音频：AVFoundation / AVSpeechSynthesizer"
        ]))
        contentStack.addArrangedSubview(makeCard(title: "已实现功能", lines: [
            "登录 / 注册 / 找回密码 / 角色权限",
            "静态表视图设置页（3 个固定分组）",
            "动态表视图词库（增删、左滑、行高自适应、A-Z 索引）",
            "UILabel / UIImageView / UIButton / UISlider / UISegmentedControl / UISearchBar",
            "UIActivityIndicatorView + UIAlertController 异常处理",
            "UITabBarController + UINavigationController + 模态跳转",
            "系统委托协议全套实现",
            "艾宾浩斯复习计划与 7 天趋势图",
            "错题本 / 联网查词 / JSON 导入导出 / 语音朗读"
        ]))
        contentStack.addArrangedSubview(makeCard(title: "课程信息", lines: [
            "2026 秋《移动平台应用开发》期末大作业",
            "选题：随身记单词 iOS App 开发"
        ]))

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -16),
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -32)
        ])
    }

    private func makeCard(title: String, lines: [String]) -> UIView {
        let card = UIView()
        Theme.applyCardStyle(to: card)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.boldSystemFont(ofSize: 15)
        titleLabel.textColor = Theme.textPrimary

        var views: [UIView] = [titleLabel]
        for line in lines {
            let label = UILabel()
            label.text = "·  " + line
            label.font = Theme.bodyFont(13)
            label.textColor = Theme.textSecondary
            label.numberOfLines = 0
            views.append(label)
        }

        let stack = UIStackView(arrangedSubviews: views)
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        return card
    }
}
