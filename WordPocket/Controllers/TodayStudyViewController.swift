//
//  TodayStudyViewController.swift
//  随身记单词
//
//  今日学习：
//  - 卡片式单词展示（UILabel 拼写/音标/释义 + UIImageView 星级）
//  - UIButton 卡片翻转、标记掌握
//  - UISlider 设置每日目标并实时回显
//  - 模态弹出学习完成打卡页
//

import UIKit

final class TodayStudyViewController: UIViewController {

    // MARK: - 头部

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let dateLabel = UILabel()
    private let progressLabel = UILabel()
    private let progressView = UIKitCompat.makeProgressView()

    // MARK: - 单词卡片

    private let cardView = UIView()
    private let categoryLabel = UILabel()
    private let starsView = StarRatingView()
    private let spellingLabel = UILabel()
    private let phoneticLabel = UILabel()
    private let meaningLabel = UILabel()
    private let exampleLabel = UILabel()
    private let flipButton = UIButton(type: .system)
    private let playButton = UIButton(type: .system)

    // MARK: - 操作按钮

    private let unknownButton = UIButton(type: .system)
    private let knowButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)

    // MARK: - 每日目标

    private let goalCard = UIView()
    private let goalTitleLabel = UILabel()
    private let goalValueLabel = UILabel()
    private let goalSlider = UISlider()

    // MARK: - 完成态

    private let completionView = UIView()
    private let completionLabel = UILabel()
    private let checkInButton = UIButton(type: .system)

    // MARK: - 数据

    private var queue: [Word] = []
    private var currentIndex = 0
    private var showingMeaning = false
    private var sessionStart: Date?

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "今日学习"
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "返回", style: .plain, target: nil, action: nil)
        setupUI()
        buildQueue()
        refreshHeader()
        showCurrentWord(animated: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if queue.isEmpty {
            buildQueue()
            showCurrentWord(animated: false)
        }
        refreshHeader()
        refreshGoalSection()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        sessionStart = Date()
        if SettingsStore.shared.autoPlay, currentIndex < queue.count {
            AudioService.shared.speak(queue[currentIndex].spelling, loops: 1)
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        AudioService.shared.stop()
        if let start = sessionStart {
            StudyStore.shared.addStudyDuration(Date().timeIntervalSince(start))
            sessionStart = nil
        }
    }

    // MARK: - UI 搭建

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        dateLabel.font = Theme.bodyFont(13)
        dateLabel.textColor = Theme.textSecondary

        progressLabel.font = UIFont.boldSystemFont(ofSize: 17)
        progressLabel.textColor = Theme.textPrimary

        progressView.progressTintColor = Theme.primary
        progressView.trackTintColor = Theme.separator
        progressView.layer.cornerRadius = 3
        progressView.layer.masksToBounds = true
        progressView.heightAnchor.constraint(equalToConstant: 6).isActive = true

        setupCard()
        setupActionButtons()
        setupGoalCard()
        setupCompletionView()

        let headerStack = UIStackView(arrangedSubviews: [dateLabel, progressLabel, progressView])
        headerStack.axis = .vertical
        headerStack.spacing = 8

        contentStack.addArrangedSubview(headerStack)
        contentStack.addArrangedSubview(cardView)
        contentStack.addArrangedSubview(unknownButton)
        contentStack.addArrangedSubview(knowButton)
        contentStack.addArrangedSubview(nextButton)
        contentStack.addArrangedSubview(goalCard)
        contentStack.addArrangedSubview(completionView)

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

    private func setupCard() {
        Theme.applyCardStyle(to: cardView)
        cardView.translatesAutoresizingMaskIntoConstraints = false

        categoryLabel.font = UIFont.systemFont(ofSize: 11)
        categoryLabel.textColor = Theme.primary
        categoryLabel.textAlignment = .center
        categoryLabel.backgroundColor = Theme.primary.withAlphaComponent(0.08)
        categoryLabel.layer.cornerRadius = 4
        categoryLabel.layer.masksToBounds = true
        categoryLabel.heightAnchor.constraint(equalToConstant: 20).isActive = true
        categoryLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 64).isActive = true

        spellingLabel.font = UIFont.boldSystemFont(ofSize: 34)
        spellingLabel.textColor = Theme.textPrimary
        spellingLabel.textAlignment = .center
        spellingLabel.numberOfLines = 0
        spellingLabel.adjustsFontSizeToFitWidth = true
        spellingLabel.minimumScaleFactor = 0.6

        phoneticLabel.font = Theme.monoFont(14)
        phoneticLabel.textColor = Theme.textSecondary
        phoneticLabel.textAlignment = .center
        phoneticLabel.numberOfLines = 0

        meaningLabel.font = Theme.bodyFont(17)
        meaningLabel.textColor = Theme.textPrimary
        meaningLabel.textAlignment = .center
        meaningLabel.numberOfLines = 0

        exampleLabel.font = UIFont.italicSystemFont(ofSize: 13)
        exampleLabel.textColor = Theme.textSecondary
        exampleLabel.textAlignment = .center
        exampleLabel.numberOfLines = 0

        let separator = UIView()
        separator.backgroundColor = Theme.separator
        separator.heightAnchor.constraint(equalToConstant: 1).isActive = true

        playButton.setTitle("🔊 朗读", for: .normal)
        playButton.setTitleColor(Theme.primary, for: .normal)
        playButton.titleLabel?.font = Theme.bodyFont(15)
        playButton.layer.borderWidth = 1
        playButton.layer.borderColor = Theme.primary.withAlphaComponent(0.4).cgColor
        playButton.layer.cornerRadius = Theme.controlCorner
        playButton.heightAnchor.constraint(equalToConstant: 38).isActive = true
        playButton.addTarget(self, action: #selector(playTapped), for: .touchUpInside)

        flipButton.setTitle("显示释义", for: .normal)
        flipButton.setTitleColor(UIColor.white, for: .normal)
        flipButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        flipButton.backgroundColor = Theme.primary
        flipButton.layer.cornerRadius = Theme.controlCorner
        flipButton.layer.masksToBounds = true
        flipButton.heightAnchor.constraint(equalToConstant: 38).isActive = true
        flipButton.addTarget(self, action: #selector(flipTapped), for: .touchUpInside)

        let buttonRow = UIStackView(arrangedSubviews: [playButton, flipButton])
        buttonRow.axis = .horizontal
        buttonRow.spacing = 10
        buttonRow.distribution = .fillEqually

        let tagRow = UIStackView(arrangedSubviews: [categoryLabel, UIView(), starsView])
        tagRow.axis = .horizontal
        tagRow.spacing = 8
        tagRow.alignment = .center

        let cardStack = UIStackView(arrangedSubviews: [
            tagRow, spellingLabel, phoneticLabel, separator, meaningLabel, exampleLabel, buttonRow
        ])
        cardStack.axis = .vertical
        cardStack.spacing = 12
        cardStack.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(cardStack)

        NSLayoutConstraint.activate([
            cardStack.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 18),
            cardStack.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -18),
            cardStack.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 18),
            cardStack.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -18),
            cardView.heightAnchor.constraint(greaterThanOrEqualToConstant: 250)
        ])
    }

    private func setupActionButtons() {
        unknownButton.setTitle("不认识，加入错题本", for: .normal)
        unknownButton.setTitleColor(Theme.danger, for: .normal)
        unknownButton.titleLabel?.font = Theme.bodyFont(16)
        unknownButton.layer.borderWidth = 1
        unknownButton.layer.borderColor = Theme.danger.withAlphaComponent(0.4).cgColor
        unknownButton.layer.cornerRadius = Theme.controlCorner
        unknownButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        unknownButton.addTarget(self, action: #selector(unknownTapped), for: .touchUpInside)

        knowButton.setTitle("认识了，下一个", for: .normal)
        knowButton.setTitleColor(UIColor.white, for: .normal)
        knowButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        knowButton.backgroundColor = Theme.success
        knowButton.layer.cornerRadius = Theme.controlCorner
        knowButton.layer.masksToBounds = true
        knowButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        knowButton.addTarget(self, action: #selector(knowTapped), for: .touchUpInside)

        nextButton.setTitle("跳过这个词", for: .normal)
        nextButton.setTitleColor(Theme.textSecondary, for: .normal)
        nextButton.titleLabel?.font = Theme.bodyFont(14)
        nextButton.heightAnchor.constraint(equalToConstant: 32).isActive = true
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
    }

    private func setupGoalCard() {
        Theme.applyCardStyle(to: goalCard)

        goalTitleLabel.text = "每日学习目标"
        goalTitleLabel.font = UIFont.boldSystemFont(ofSize: 15)
        goalTitleLabel.textColor = Theme.textPrimary

        goalValueLabel.font = UIFont.boldSystemFont(ofSize: 15)
        goalValueLabel.textColor = Theme.primary
        goalValueLabel.textAlignment = .right
        goalValueLabel.text = "\(SettingsStore.shared.dailyGoal) 个"

        goalSlider.minimumValue = Float(AppConfig.minDailyGoal)
        goalSlider.maximumValue = Float(AppConfig.maxDailyGoal)
        goalSlider.value = Float(SettingsStore.shared.dailyGoal)
        goalSlider.minimumTrackTintColor = Theme.primary
        goalSlider.maximumTrackTintColor = Theme.separator
        goalSlider.addTarget(self, action: #selector(goalChanged(_:)), for: .valueChanged)

        let titleRow = UIStackView(arrangedSubviews: [goalTitleLabel, UIView(), goalValueLabel])
        titleRow.axis = .horizontal
        titleRow.spacing = 8

        let stack = UIStackView(arrangedSubviews: [titleRow, goalSlider])
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        goalCard.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: goalCard.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: goalCard.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: goalCard.topAnchor, constant: 14),
            stack.bottomAnchor.constraint(equalTo: goalCard.bottomAnchor, constant: -14)
        ])
    }

    private func setupCompletionView() {
        Theme.applyCardStyle(to: completionView)
        completionView.isHidden = true

        completionLabel.text = "🎉 今日任务已完成"
        completionLabel.font = Theme.titleFont(20)
        completionLabel.textColor = Theme.textPrimary
        completionLabel.textAlignment = .center
        completionLabel.numberOfLines = 0

        let tip = UILabel()
        tip.text = "坚持打卡，连续 7 天会有惊喜哦"
        tip.font = Theme.bodyFont(13)
        tip.textColor = Theme.textSecondary
        tip.textAlignment = .center
        tip.numberOfLines = 0

        Theme.applyPrimaryButtonStyle(to: checkInButton)
        checkInButton.setTitle("完成打卡", for: .normal)
        checkInButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
        checkInButton.addTarget(self, action: #selector(checkInTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [completionLabel, tip, checkInButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        completionView.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: completionView.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: completionView.trailingAnchor, constant: -18),
            stack.topAnchor.constraint(equalTo: completionView.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: completionView.bottomAnchor, constant: -18)
        ])
    }

    // MARK: - 数据

    /// 组队逻辑：优先到期复习词，再补充未掌握的新词，数量取每日目标
    private func buildQueue() {
        let goal = max(SettingsStore.shared.dailyGoal, 1)
        let all = WordStore.shared.words
        var candidates = all.filter { !$0.isMastered }
        if candidates.isEmpty {
            candidates = all
        }
        candidates.sort { lhs, rhs in
            if lhs.isDue != rhs.isDue {
                return lhs.isDue
            }
            return lhs.nextReview < rhs.nextReview
        }
        queue = Array(candidates.prefix(goal))
        currentIndex = 0
    }

    private func refreshHeader() {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M 月 d 日 EEEE"
        dateLabel.text = formatter.string(from: Date())

        let learned = StudyStore.shared.todayRecord().learnedCount
        let goal = max(SettingsStore.shared.dailyGoal, 1)
        progressLabel.text = "今日已学 \(learned) / \(goal) 个"
        let progress = min(Float(learned) / Float(goal), 1.0)
        progressView.setProgress(progress, animated: true)
    }

    private func refreshGoalSection() {
        goalValueLabel.text = "\(SettingsStore.shared.dailyGoal) 个"
        goalSlider.value = Float(SettingsStore.shared.dailyGoal)
    }

    private func showCurrentWord(animated: Bool) {
        guard currentIndex < queue.count else {
            showCompletion()
            return
        }
        completionView.isHidden = true
        cardView.isHidden = false
        [unknownButton, knowButton, nextButton].forEach { $0.isHidden = false }

        let word = queue[currentIndex]
        spellingLabel.text = word.spelling
        phoneticLabel.text = word.phonetic.isEmpty ? "暂无音标" : word.phonetic
        meaningLabel.text = word.meaning
        exampleLabel.text = word.example.isEmpty ? "" : "例：\(word.example)"
        categoryLabel.text = word.category
        starsView.starCount = word.level
        showingMeaning = false
        applyCardFace()
        if animated {
            UIView.transition(with: cardView, duration: 0.3, options: .transitionCrossDissolve, animations: nil, completion: nil)
        }
        if SettingsStore.shared.autoPlay {
            AudioService.shared.speak(word.spelling, loops: 1)
        }
    }

    private func showCompletion() {
        cardView.isHidden = true
        [unknownButton, knowButton, nextButton].forEach { $0.isHidden = true }
        completionView.isHidden = false
        completionLabel.text = "🎉 今日任务已完成"
    }

    /// 卡片正反面：正面看拼写，翻面看释义与例句
    private func applyCardFace() {
        meaningLabel.isHidden = !showingMeaning
        exampleLabel.isHidden = !showingMeaning
        flipButton.setTitle(showingMeaning ? "返回单词" : "显示释义", for: .normal)
    }

    private func advance() {
        currentIndex += 1
        if currentIndex >= queue.count {
            showCompletion()
        } else {
            showCurrentWord(animated: true)
        }
        refreshHeader()
    }

    // MARK: - 交互

    @objc private func flipTapped() {
        showingMeaning = !showingMeaning
        let options: AnimationOptionsCompat = showingMeaning ? .transitionFlipFromRight : .transitionFlipFromLeft
        UIView.transition(with: cardView, duration: 0.4, options: [options, .showHideTransitionViews], animations: {
            self.applyCardFace()
        }, completion: nil)
    }

    @objc private func playTapped() {
        guard currentIndex < queue.count else { return }
        AudioService.shared.speak(queue[currentIndex].spelling, loops: SettingsStore.shared.loopCount)
    }

    @objc private func knowTapped() {
        guard currentIndex < queue.count else { return }
        let word = queue[currentIndex]
        // 认识 = 按艾宾浩斯推进一个复习阶段（1→2→4→7→15→30 天）；
        // 走完最后一个阶段才算「已掌握」。
        // 原写法先 toggle 掌握再推进阶段：一次「认识」就直接掌握、复习计划失效，
        // 且队列里全是已掌握单词时 toggle 会把它们反而改成未掌握。
        StudyStore.shared.markLearned(word)
        if word.stage >= AppConfig.reviewIntervals.count - 1 && !word.isMastered {
            StudyStore.shared.markMastered(word)
        }
        advance()
    }

    @objc private func unknownTapped() {
        guard currentIndex < queue.count else { return }
        let word = queue[currentIndex]
        let sheet = UIAlertController(title: "这个词怎么没记住？", message: "选择后会加入错题本，并按艾宾浩斯曲线重新安排复习", preferredStyle: .actionSheet)
        let reasons = ["完全遗忘", "部分遗忘", "忘记中文词义"]
        for reason in reasons {
            sheet.addAction(UIAlertAction(title: reason, style: .default, handler: { [weak self] _ in
                StudyStore.shared.markWrong(word, reason: reason)
                StudyStore.shared.markLearned(word, advance: false)
                self?.advance()
            }))
        }
        sheet.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        // iPad 上 actionSheet 需要锚点，否则会崩溃
        if let popover = sheet.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
            popover.permittedArrowDirections = []
        }
        present(sheet, animated: true, completion: nil)
    }

    @objc private func nextTapped() {
        advance()
    }

    @objc private func goalChanged(_ sender: UISlider) {
        let value = Int((sender.value / 5.0).rounded()) * 5
        goalValueLabel.text = "\(value) 个"
        SettingsStore.shared.dailyGoal = value
        refreshHeader()
    }

    @objc private func checkInTapped() {
        let controller = CheckInViewController()
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true, completion: nil)
    }
}
