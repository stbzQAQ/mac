//
//  WordDetailViewController.swift
//  随身记单词
//
//  单词详情：由 UINavigationController 压栈进入（树形导航），
//  展示完整释义、复习计划与操作入口。
//

import UIKit

final class WordDetailViewController: UIViewController {

    private let word: Word

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let spellingLabel = UILabel()
    private let phoneticLabel = UILabel()
    private let starsView = StarRatingView()
    private let categoryLabel = UILabel()
    private let meaningCard = UIView()
    private let statsCard = UIView()
    private let masteredButton = UIButton(type: .system)
    private let wrongButton = UIButton(type: .system)
    private let deleteButton = UIButton(type: .system)

    // MARK: - 初始化

    init(word: Word) {
        self.word = word
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "单词详情"
        setupUI()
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

        spellingLabel.font = UIFont.boldSystemFont(ofSize: 34)
        spellingLabel.textColor = Theme.textPrimary
        spellingLabel.textAlignment = .center
        spellingLabel.numberOfLines = 0

        phoneticLabel.font = Theme.monoFont(15)
        phoneticLabel.textColor = Theme.textSecondary
        phoneticLabel.textAlignment = .center

        categoryLabel.font = UIFont.systemFont(ofSize: 12)
        categoryLabel.textColor = Theme.primary

        let tagRow = UIStackView(arrangedSubviews: [UIView(), starsView, categoryLabel, UIView()])
        tagRow.axis = .horizontal
        tagRow.spacing = 10
        tagRow.alignment = .center

        Theme.applyCardStyle(to: meaningCard)
        Theme.applyCardStyle(to: statsCard)

        Theme.applyPrimaryButtonStyle(to: masteredButton)
        masteredButton.setTitle("标记为已掌握", for: .normal)
        masteredButton.heightAnchor.constraint(equalToConstant: 46).isActive = true
        masteredButton.addTarget(self, action: #selector(masteredTapped), for: .touchUpInside)

        Theme.applySecondaryButtonStyle(to: wrongButton)
        wrongButton.setTitle("加入错题本", for: .normal)
        wrongButton.heightAnchor.constraint(equalToConstant: 46).isActive = true
        wrongButton.addTarget(self, action: #selector(wrongTapped), for: .touchUpInside)

        deleteButton.setTitle("删除这个单词", for: .normal)
        deleteButton.setTitleColor(Theme.danger, for: .normal)
        deleteButton.titleLabel?.font = Theme.bodyFont(14)
        deleteButton.heightAnchor.constraint(equalToConstant: 40).isActive = true
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)

        contentStack.addArrangedSubview(spellingLabel)
        contentStack.addArrangedSubview(phoneticLabel)
        contentStack.addArrangedSubview(tagRow)
        contentStack.addArrangedSubview(meaningCard)
        contentStack.addArrangedSubview(statsCard)
        contentStack.addArrangedSubview(masteredButton)
        contentStack.addArrangedSubview(wrongButton)
        contentStack.addArrangedSubview(deleteButton)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 24),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -30),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }

    private func render() {
        spellingLabel.text = word.spelling
        phoneticLabel.text = (word.phonetic.isEmpty ? "暂无音标" : word.phonetic) + "   " + word.category
        starsView.starCount = word.level
        categoryLabel.text = word.levelType.title

        let meaningTitle = makeLabel("释义", font: UIFont.boldSystemFont(ofSize: 13), color: Theme.textSecondary)
        let meaningLabel = makeLabel(word.meaning, font: Theme.bodyFont(17), color: Theme.textPrimary)

        let exampleTitle = makeLabel("例句", font: UIFont.boldSystemFont(ofSize: 13), color: Theme.textSecondary)
        let exampleLabel = makeLabel(word.example.isEmpty ? "暂无例句" : word.example,
                                     font: UIFont.italicSystemFont(ofSize: 14),
                                     color: Theme.textSecondary)

        let meaningStack = UIStackView(arrangedSubviews: [meaningTitle, meaningLabel, exampleTitle, exampleLabel])
        meaningStack.axis = .vertical
        meaningStack.spacing = 8
        meaningStack.translatesAutoresizingMaskIntoConstraints = false
        meaningCard.addSubview(meaningStack)
        NSLayoutConstraint.activate([
            meaningStack.leadingAnchor.constraint(equalTo: meaningCard.leadingAnchor, constant: 16),
            meaningStack.trailingAnchor.constraint(equalTo: meaningCard.trailingAnchor, constant: -16),
            meaningStack.topAnchor.constraint(equalTo: meaningCard.topAnchor, constant: 16),
            meaningStack.bottomAnchor.constraint(equalTo: meaningCard.bottomAnchor, constant: -16)
        ])

        let infoStack = UIStackView(arrangedSubviews: [
            makeInfoRow("复习阶段", value: "第 \(word.stage + 1) 阶段"),
            makeInfoRow("下次复习", value: word.reviewDescription),
            makeInfoRow("错误次数", value: "\(word.wrongCount) 次"),
            makeInfoRow("所属分类", value: word.category)
        ])
        infoStack.axis = .vertical
        infoStack.spacing = 10
        infoStack.translatesAutoresizingMaskIntoConstraints = false
        statsCard.addSubview(infoStack)
        NSLayoutConstraint.activate([
            infoStack.leadingAnchor.constraint(equalTo: statsCard.leadingAnchor, constant: 16),
            infoStack.trailingAnchor.constraint(equalTo: statsCard.trailingAnchor, constant: -16),
            infoStack.topAnchor.constraint(equalTo: statsCard.topAnchor, constant: 16),
            infoStack.bottomAnchor.constraint(equalTo: statsCard.bottomAnchor, constant: -16)
        ])

        let playItem = UIBarButtonItem(title: "🔊 朗读", style: .plain, target: self, action: #selector(playTapped))
        navigationItem.rightBarButtonItem = playItem

        updateMasteredButton()
    }

    private func updateMasteredButton() {
        if word.isMastered {
            masteredButton.setTitle("取消已掌握", for: .normal)
            masteredButton.backgroundColor = Theme.textSecondary
        } else {
            masteredButton.setTitle("标记为已掌握", for: .normal)
            masteredButton.backgroundColor = Theme.primary
        }
    }

    private func makeLabel(_ text: String, font: UIFont, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = font
        label.textColor = color
        label.numberOfLines = 0
        return label
    }

    private func makeInfoRow(_ title: String, value: String) -> UIView {
        let left = makeLabel(title, font: Theme.bodyFont(14), color: Theme.textSecondary)
        let right = makeLabel(value, font: Theme.bodyFont(14), color: Theme.textPrimary)
        right.textAlignment = .right
        let row = UIStackView(arrangedSubviews: [left, right])
        row.axis = .horizontal
        row.spacing = 12
        return row
    }

    // MARK: - 事件

    @objc private func playTapped() {
        AudioService.shared.speak(word.spelling, loops: SettingsStore.shared.loopCount)
    }

    @objc private func masteredTapped() {
        StudyStore.shared.markMastered(word)
        updateMasteredButton()
        showToast(word.isMastered ? "已标记为掌握" : "已加入待复习")
    }

    @objc private func wrongTapped() {
        let sheet = UIAlertController(title: "加入错题本", message: "选择错误原因", preferredStyle: .actionSheet)
        for reason in ["完全遗忘", "部分遗忘", "忘记中文词义"] {
            sheet.addAction(UIAlertAction(title: reason, style: .default, handler: { [weak self] _ in
                guard let strongSelf = self else { return }
                StudyStore.shared.markWrong(strongSelf.word, reason: reason)
                strongSelf.showToast("已加入错题本：\(reason)")
            }))
        }
        sheet.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        if let popover = sheet.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
            popover.permittedArrowDirections = []
        }
        present(sheet, animated: true, completion: nil)
    }

    @objc private func deleteTapped() {
        showConfirm(title: "删除单词", message: "删除后该单词的学习记录也会一并移除，确认删除？", destructive: true) { [weak self] in
            guard let strongSelf = self else { return }
            WordStore.shared.remove(word: strongSelf.word)
            _ = strongSelf.navigationController?.popViewController(animated: true)
        }
    }

    private func showToast(_ message: String) {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        present(alert, animated: true, completion: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            alert.dismiss(animated: true, completion: nil)
        }
    }
}
