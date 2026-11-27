//
//  WrongBookViewController.swift
//  随身记单词
//
//  错题本（选做）：按错误原因筛选，展示错误次数，支持一键移出错题本。
//  使用 UISegmentedControl 切换「全部 / 完全遗忘 / 部分遗忘 / 忘记词义」。
//

import UIKit

final class WrongBookViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let segmented = UISegmentedControl(items: ["全部", "完全遗忘", "部分遗忘", "忘词义"])
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let emptyLabel = UILabel()
    private let countLabel = UILabel()

    private var words: [Word] = []

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "错题本"
        setupUI()
        reloadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }

    // MARK: - UI

    private func setupUI() {
        segmented.selectedSegmentIndex = 0
        segmented.tintColor = Theme.danger
        segmented.addTarget(self, action: #selector(filterChanged), for: .valueChanged)
        segmented.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(segmented)

        countLabel.font = Theme.bodyFont(12)
        countLabel.textColor = Theme.textSecondary
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(countLabel)

        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = TableViewMetric.automaticDimension
        tableView.estimatedRowHeight = 84
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.register(WordCardCell.self, forCellReuseIdentifier: WordCardCell.reuseIdentifier)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        emptyLabel.text = "还没有错题，继续保持！"
        emptyLabel.font = Theme.bodyFont(15)
        emptyLabel.textColor = Theme.textSecondary
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.isHidden = true
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            segmented.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmented.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            segmented.topAnchor.constraint(equalTo: view.topAnchor, constant: 10),

            countLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            countLabel.topAnchor.constraint(equalTo: segmented.bottomAnchor, constant: 8),

            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: countLabel.bottomAnchor, constant: 4),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }

    // MARK: - 数据

    private func reloadData() {
        let all = WordStore.shared.wrongWords()
        if segmented.selectedSegmentIndex == 0 {
            words = all
        } else {
            let reasons = ["完全遗忘", "部分遗忘", "忘记中文词义"]
            let index = segmented.selectedSegmentIndex - 1
            let target = reasons[max(min(index, reasons.count - 1), 0)]
            words = all.filter { $0.wrongReason == target }
        }
        tableView.reloadData()
        countLabel.text = "共 \(words.count) 个错题"
        emptyLabel.isHidden = !words.isEmpty
    }

    @objc private func filterChanged() {
        reloadData()
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return words.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: WordCardCell.reuseIdentifier, for: indexPath)
        if let card = cell as? WordCardCell {
            let word = words[indexPath.row]
            card.configure(with: word)
        }
        return cell
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let word = words[indexPath.row]
        let detail = WordDetailViewController(word: word)
        navigationController?.pushViewController(detail, animated: true)
    }

    func tableView(_ tableView: UITableView, titleForDeleteConfirmationButtonForRowAt indexPath: IndexPath) -> String? {
        return "移出错题本"
    }

    func tableView(_ tableView: UITableView, commit editingStyle: TableViewMetric.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        guard indexPath.row < words.count else { return }
        let word = words[indexPath.row]
        word.wrongReason = ""
        WordStore.shared.update(word)
        reloadData()
    }
}
