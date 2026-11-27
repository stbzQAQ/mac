//
//  CheckInViewController.swift
//  随身记单词
//
//  学习完成打卡页（模态弹窗，overFullScreen + 半透明遮罩）：
//  - 展示今日学习数据与连续打卡天数
//  - 一键 dismiss 返回原页面
//

import UIKit

final class CheckInViewController: UIViewController {

    private let dimView = UIView()
    private let card = UIView()
    private let titleLabel = UILabel()
    private let streakLabel = UILabel()
    private let detailLabel = UILabel()
    private let confirmButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupUI()
        render()
    }

    // MARK: - UI

    private func setupUI() {
        dimView.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        dimView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(dimView)

        card.backgroundColor = Theme.card
        card.layer.cornerRadius = 20
        card.layer.masksToBounds = true
        card.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(card)

        titleLabel.text = "今日打卡"
        titleLabel.font = Theme.titleFont(22)
        titleLabel.textColor = Theme.textPrimary
        titleLabel.textAlignment = .center

        streakLabel.font = UIFont.boldSystemFont(ofSize: 44)
        streakLabel.textColor = Theme.primary
        streakLabel.textAlignment = .center

        detailLabel.font = Theme.bodyFont(14)
        detailLabel.textColor = Theme.textSecondary
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 0

        Theme.applyPrimaryButtonStyle(to: confirmButton)
        confirmButton.setTitle("确认打卡", for: .normal)
        confirmButton.heightAnchor.constraint(equalToConstant: 46).isActive = true
        confirmButton.addTarget(self, action: #selector(confirmTapped), for: .touchUpInside)

        closeButton.setTitle("稍后再来", for: .normal)
        closeButton.setTitleColor(Theme.textSecondary, for: .normal)
        closeButton.titleLabel?.font = Theme.bodyFont(14)
        closeButton.heightAnchor.constraint(equalToConstant: 32).isActive = true
        closeButton.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [titleLabel, streakLabel, detailLabel, confirmButton, closeButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.addSubview(stack)

        NSLayoutConstraint.activate([
            dimView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimView.topAnchor.constraint(equalTo: view.topAnchor),
            dimView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            card.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 36),
            card.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -36),

            stack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 22),
            stack.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -22),
            stack.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            stack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18)
        ])
    }

    private func render() {
        let record = StudyStore.shared.todayRecord()
        let streak = StudyStore.shared.streak()
        streakLabel.text = "\(streak) 天"
        detailLabel.text = "今日已学 \(record.learnedCount) 个单词，掌握 \(record.masteredCount) 个\n错题 \(record.wrongCount) 个 · 打卡天数 \(StudyStore.shared.checkedInDays) 天"
        if record.checkedIn {
            confirmButton.setTitle("今天已打卡", for: .normal)
            confirmButton.backgroundColor = Theme.success
        }
    }

    // MARK: - 事件

    @objc private func confirmTapped() {
        let success = StudyStore.shared.checkIn()
        if success {
            confirmButton.setTitle("打卡成功 ✓", for: .normal)
            confirmButton.backgroundColor = Theme.success
            if #available(iOS 10.0, *) {
                let generator = UINotificationFeedbackGenerator()
                generator.notificationOccurred(.success)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                self?.dismiss(animated: true, completion: nil)
            }
        } else {
            dismiss(animated: true, completion: nil)
        }
    }

    @objc private func closeTapped() {
        dismiss(animated: true, completion: nil)
    }
}
