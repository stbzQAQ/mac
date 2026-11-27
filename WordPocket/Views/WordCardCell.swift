//
//  WordCardCell.swift
//  随身记单词
//
//  词库列表自定义单元格：
//  - 复用 identifier 统一管理，配合行高自适应
//  - 左侧难度色条 + 单词 + 音标 + 释义 + 星级 + 复习状态
//

import UIKit

final class WordCardCell: UITableViewCell {

    static let reuseIdentifier = "WordCardCell"

    // MARK: - 子视图

    private let levelBar = UIView()
    private let spellingLabel = UILabel()
    private let phoneticLabel = UILabel()
    private let meaningLabel = UILabel()
    private let stars = StarRatingView()
    private let categoryLabel = UILabel()
    private let reviewLabel = UILabel()
    private let masteredTag = UILabel()

    // MARK: - 初始化

    override init(style: CellStyleCompat, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        setupUI()
    }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        let container = UIView()
        container.backgroundColor = Theme.card
        container.layer.cornerRadius = 12
        container.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(container)

        levelBar.layer.cornerRadius = 2
        levelBar.translatesAutoresizingMaskIntoConstraints = false

        spellingLabel.font = UIFont.boldSystemFont(ofSize: 18)
        spellingLabel.textColor = Theme.textPrimary
        spellingLabel.setContentCompressionResistancePriority(LayoutPriorityCompat.required, for: .horizontal)

        phoneticLabel.font = Theme.monoFont(12)
        phoneticLabel.textColor = Theme.textSecondary

        meaningLabel.font = Theme.bodyFont(14)
        meaningLabel.textColor = Theme.textSecondary
        meaningLabel.numberOfLines = 0

        categoryLabel.font = UIFont.systemFont(ofSize: 11)
        categoryLabel.textColor = Theme.primary
        categoryLabel.backgroundColor = Theme.primary.withAlphaComponent(0.08)
        categoryLabel.layer.cornerRadius = 4
        categoryLabel.layer.masksToBounds = true
        categoryLabel.textAlignment = .center

        reviewLabel.font = UIFont.systemFont(ofSize: 11)
        reviewLabel.textColor = Theme.textSecondary
        reviewLabel.textAlignment = .right

        masteredTag.font = UIFont.boldSystemFont(ofSize: 11)
        masteredTag.textColor = Theme.success
        masteredTag.text = "已掌握"
        masteredTag.isHidden = true

        let titleStack = UIStackView(arrangedSubviews: [spellingLabel, phoneticLabel, UIView()])
        titleStack.axis = .horizontal
        titleStack.spacing = 8
        titleStack.alignment = .center

        let tagStack = UIStackView(arrangedSubviews: [stars, categoryLabel, masteredTag, UIView(), reviewLabel])
        tagStack.axis = .horizontal
        tagStack.spacing = 8
        tagStack.alignment = .center

        let stack = UIStackView(arrangedSubviews: [titleStack, meaningLabel, tagStack])
        stack.axis = .vertical
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false

        container.addSubviews(levelBar, stack)

        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            container.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            container.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            container.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),

            levelBar.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 10),
            levelBar.topAnchor.constraint(equalTo: container.topAnchor, constant: 14),
            levelBar.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -14),
            levelBar.widthAnchor.constraint(equalToConstant: 4),

            stack.leadingAnchor.constraint(equalTo: levelBar.trailingAnchor, constant: 10),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -12),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),

            categoryLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 52),
            categoryLabel.heightAnchor.constraint(equalToConstant: 18)
        ])
    }

    // MARK: - 绑定数据

    func configure(with word: Word) {
        spellingLabel.text = word.spelling
        phoneticLabel.text = word.phonetic.isEmpty ? "" : word.phonetic
        meaningLabel.text = word.meaning
        stars.starCount = word.level
        categoryLabel.text = word.category
        reviewLabel.text = word.reviewDescription
        levelBar.backgroundColor = word.levelType.color
        masteredTag.isHidden = !word.isMastered
        reviewLabel.textColor = word.isDue ? Theme.danger : Theme.textSecondary
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        spellingLabel.text = nil
        phoneticLabel.text = nil
        meaningLabel.text = nil
        reviewLabel.text = nil
        masteredTag.isHidden = true
    }
}
