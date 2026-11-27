//
//  StatsViewController.swift
//  随身记单词
//
//  学习统计：
//  - 近 7 天打卡趋势柱状图（选做「数据可视化」）
//  - 累计学习量、掌握率、连续打卡、总时长
//  - 由 UINavigationController 压栈进入（也可作为独立 Tab）
//

import UIKit

final class StatsViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let chartCard = UIView()
    private let chartView = BarChartView()
    private let summaryCard = UIView()
    private let breakdownCard = UIView()

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "学习统计"
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        render()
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

        contentStack.addArrangedSubview(makeChartCard())
        contentStack.addArrangedSubview(makeSummaryCard())
        contentStack.addArrangedSubview(makeBreakdownCard())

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

    private func makeChartCard() -> UIView {
        Theme.applyCardStyle(to: chartCard)

        let title = UILabel()
        title.text = "近 7 天学习趋势"
        title.font = UIFont.boldSystemFont(ofSize: 16)
        title.textColor = Theme.textPrimary

        let subtitle = UILabel()
        subtitle.text = "柱状图为每日新学单词数，最右侧为今天"
        subtitle.font = Theme.bodyFont(12)
        subtitle.textColor = Theme.textSecondary
        subtitle.numberOfLines = 0

        chartView.translatesAutoresizingMaskIntoConstraints = false
        chartView.heightAnchor.constraint(equalToConstant: 190).isActive = true

        let stack = UIStackView(arrangedSubviews: [title, subtitle, chartView])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        chartCard.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: chartCard.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: chartCard.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: chartCard.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: chartCard.bottomAnchor, constant: -16)
        ])
        return chartCard
    }

    private func makeSummaryCard() -> UIView {
        Theme.applyCardStyle(to: summaryCard)
        return summaryCard
    }

    private func makeBreakdownCard() -> UIView {
        Theme.applyCardStyle(to: breakdownCard)
        return breakdownCard
    }

    // MARK: - 渲染

    private func render() {
        let trend = StudyStore.shared.trend(days: 7)
        chartView.data = trend.map { (label: $0.day, value: $0.count) }

        rebuildSummary()
        rebuildBreakdown()
    }

    private func rebuildSummary() {
        summaryCard.subviews.forEach { $0.removeFromSuperview() }

        let total = WordStore.shared.count
        let mastered = WordStore.shared.masteredCount
        let rate = total > 0 ? Int(Double(mastered) / Double(total) * 100) : 0
        let hours = StudyStore.shared.totalDuration / 3600.0

        let items: [(String, String, UIColor)] = [
            ("累计学习", "\(StudyStore.shared.totalLearned)", Theme.primary),
            ("掌握率", "\(rate)%", Theme.success),
            ("连续打卡", "\(StudyStore.shared.streak()) 天", Theme.accent),
            ("学习时长", String(format: "%.1fh", hours), Theme.primaryDark)
        ]

        var columns: [UIView] = []
        for item in items {
            let value = UILabel()
            value.text = item.1
            value.font = UIFont.boldSystemFont(ofSize: 19)
            value.textColor = item.2
            value.textAlignment = .center
            value.adjustsFontSizeToFitWidth = true
            value.minimumScaleFactor = 0.7

            let name = UILabel()
            name.text = item.0
            name.font = Theme.bodyFont(11)
            name.textColor = Theme.textSecondary
            name.textAlignment = .center

            let column = UIStackView(arrangedSubviews: [value, name])
            column.axis = .vertical
            column.spacing = 4
            columns.append(column)
        }

        let row = UIStackView(arrangedSubviews: columns)
        row.axis = .horizontal
        row.distribution = .fillEqually
        row.spacing = 6
        row.translatesAutoresizingMaskIntoConstraints = false
        summaryCard.addSubview(row)

        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: summaryCard.leadingAnchor, constant: 12),
            row.trailingAnchor.constraint(equalTo: summaryCard.trailingAnchor, constant: -12),
            row.topAnchor.constraint(equalTo: summaryCard.topAnchor, constant: 16),
            row.bottomAnchor.constraint(equalTo: summaryCard.bottomAnchor, constant: -16)
        ])
    }

    private func rebuildBreakdown() {
        breakdownCard.subviews.forEach { $0.removeFromSuperview() }

        let title = UILabel()
        title.text = "词库分布"
        title.font = UIFont.boldSystemFont(ofSize: 15)
        title.textColor = Theme.textPrimary

        var rows: [UIView] = [title]

        for category in WordCategory.all {
            let count = WordStore.shared.words.filter { $0.category == category.rawValue }.count
            let total = max(WordStore.shared.count, 1)
            rows.append(makeProgressRow(title: category.rawValue,
                                        detail: "\(count) 个",
                                        ratio: CGFloat(count) / CGFloat(total),
                                        color: Theme.primary))
        }

        for level in [WordLevel.easy, .medium, .hard] {
            let count = WordStore.shared.words.filter { $0.level == level.rawValue }.count
            let total = max(WordStore.shared.count, 1)
            rows.append(makeProgressRow(title: "\(level.title)难度",
                                        detail: "\(count) 个",
                                        ratio: CGFloat(count) / CGFloat(total),
                                        color: level.color))
        }

        let stack = UIStackView(arrangedSubviews: rows)
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        breakdownCard.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: breakdownCard.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: breakdownCard.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: breakdownCard.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: breakdownCard.bottomAnchor, constant: -16)
        ])
    }

    private func makeProgressRow(title: String, detail: String, ratio: CGFloat, color: UIColor) -> UIView {
        let name = UILabel()
        name.text = title
        name.font = Theme.bodyFont(13)
        name.textColor = Theme.textPrimary
        name.setContentHuggingPriority(LayoutPriorityCompat.required, for: .horizontal)

        let value = UILabel()
        value.text = detail
        value.font = Theme.bodyFont(12)
        value.textColor = Theme.textSecondary
        value.textAlignment = .right
        value.setContentHuggingPriority(LayoutPriorityCompat.required, for: .horizontal)

        let bar = UIKitCompat.makeProgressView()
        bar.progressTintColor = color
        bar.trackTintColor = Theme.separator
        bar.progress = min(max(Float(ratio), 0), 1)
        bar.layer.cornerRadius = 2
        bar.layer.masksToBounds = true
        bar.heightAnchor.constraint(equalToConstant: 5).isActive = true

        let topRow = UIStackView(arrangedSubviews: [name, UIView(), value])
        topRow.axis = .horizontal
        topRow.spacing = 8

        let column = UIStackView(arrangedSubviews: [topRow, bar])
        column.axis = .vertical
        column.spacing = 5
        return column
    }
}
