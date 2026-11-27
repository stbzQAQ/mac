//
//  WordListViewController.swift
//  随身记单词
//
//  全部词库：
//  - 动态表视图：增删、左滑删除、行高自适应、单元格复用
//  - UISearchBar 实时搜索 + UISegmentedControl 分类切换
//  - A-Z 分节与右侧索引（选做项）
//  - 完整实现 UITableViewDelegate / UITableViewDataSource / UISearchBarDelegate
//

import UIKit

final class WordListViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {

    // MARK: - 子视图

    private let searchBar = UISearchBar()
    private let segmented = UISegmentedControl(items: ["全部", "待复习", "已掌握"])
    private let countLabel = UILabel()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let emptyView = UIView()
    private let emptyLabel = UILabel()

    // MARK: - 数据

    private var sections: [WordSection] = []
    private var filter: WordFilter = .all
    private var keyword = ""

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "全部词库"
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "返回", style: .plain, target: nil, action: nil)
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .add,
                                                            target: self,
                                                            action: #selector(addTapped))
        setupUI()
        reloadData()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadData()
    }

    // MARK: - UI

    private func setupUI() {
        searchBar.placeholder = "搜索单词 / 释义 / 音标"
        searchBar.delegate = self
        searchBar.searchBarStyle = .minimal
        searchBar.backgroundColor = .clear

        segmented.selectedSegmentIndex = 0
        segmented.tintColor = Theme.primary
        segmented.addTarget(self, action: #selector(filterChanged), for: .valueChanged)

        countLabel.font = Theme.bodyFont(12)
        countLabel.textColor = Theme.textSecondary

        let header = UIStackView(arrangedSubviews: [searchBar, segmented, countLabel])
        header.axis = .vertical
        header.spacing = 8
        header.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(header)

        tableView.delegate = self
        tableView.dataSource = self
        tableView.rowHeight = TableViewMetric.automaticDimension
        tableView.estimatedRowHeight = 88
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.sectionIndexColor = Theme.primary
        tableView.sectionIndexBackgroundColor = UIColor.clear
        tableView.sectionIndexTrackingBackgroundColor = Theme.primary.withAlphaComponent(0.08)
        tableView.contentInset = UIEdgeInsets(top: 4, left: 0, bottom: 20, right: 0)
        tableView.register(WordCardCell.self, forCellReuseIdentifier: WordCardCell.reuseIdentifier)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        emptyView.translatesAutoresizingMaskIntoConstraints = false
        emptyView.isHidden = true
        view.addSubview(emptyView)

        emptyLabel.text = "还没有单词\n点击右上角 + 添加第一个词"
        emptyLabel.font = Theme.bodyFont(15)
        emptyLabel.textColor = Theme.textSecondary
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        emptyView.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            header.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),

            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 4),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            emptyView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            emptyView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),

            emptyLabel.leadingAnchor.constraint(equalTo: emptyView.leadingAnchor),
            emptyLabel.trailingAnchor.constraint(equalTo: emptyView.trailingAnchor),
            emptyLabel.topAnchor.constraint(equalTo: emptyView.topAnchor),
            emptyLabel.bottomAnchor.constraint(equalTo: emptyView.bottomAnchor)
        ])
    }

    // MARK: - 数据刷新

    private func reloadData() {
        sections = WordStore.shared.sections(filter: filter, keyword: keyword)
        tableView.reloadData()

        let total = WordStore.shared.count
        let shown = sections.reduce(0) { $0 + $1.words.count }
        if keyword.isBlank {
            countLabel.text = "共 \(total) 个单词，已掌握 \(WordStore.shared.masteredCount) 个"
        } else {
            countLabel.text = "搜索到 \(shown) 个单词"
        }
        emptyView.isHidden = shown > 0
        emptyLabel.text = keyword.isBlank ? "还没有单词\n点击右上角 + 添加第一个词" : "没有找到「\(keyword)」"
    }

    // MARK: - 事件

    @objc private func addTapped() {
        let controller = AddWordViewController()
        controller.onSaved = { [weak self] in
            self?.reloadData()
        }
        let nav = UINavigationController(rootViewController: controller)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true, completion: nil)
    }

    @objc private func filterChanged() {
        filter = WordFilter(rawValue: segmented.selectedSegmentIndex) ?? .all
        reloadData()
        tableView.setContentOffset(.zero, animated: true)
    }

    // MARK: - UITableViewDataSource

    func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sections[section].words.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: WordCardCell.reuseIdentifier, for: indexPath)
        if let card = cell as? WordCardCell {
            card.configure(with: sections[indexPath.section].words[indexPath.row])
        }
        return cell
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return sections[section].letter
    }

    // MARK: - A-Z 索引

    func sectionIndexTitles(for tableView: UITableView) -> [String]? {
        return sections.map { $0.letter }
    }

    func tableView(_ tableView: UITableView, sectionForSectionIndexTitle title: String, at index: Int) -> Int {
        return index
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let word = sections[indexPath.section].words[indexPath.row]
        let detail = WordDetailViewController(word: word)
        navigationController?.pushViewController(detail, animated: true)
    }

    /// 左滑删除（系统编辑手势）
    func tableView(_ tableView: UITableView, commit editingStyle: TableViewMetric.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        guard indexPath.section < sections.count, indexPath.row < sections[indexPath.section].words.count else { return }
        let word = sections[indexPath.section].words[indexPath.row]
        WordStore.shared.remove(word: word)
        // 删除后重建分组并整体刷新，避免分区变空时 deleteRows 越界
        reloadData()
        showToast("已删除 \(word.spelling)")
    }

    func tableView(_ tableView: UITableView, titleForDeleteConfirmationButtonForRowAt indexPath: IndexPath) -> String? {
        return "删除"
    }

    // MARK: - UISearchBarDelegate

    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        keyword = searchText.trimmed()
        reloadData()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }

    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(true, animated: true)
    }

    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.setShowsCancelButton(false, animated: true)
    }

    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        keyword = ""
        searchBar.resignFirstResponder()
        reloadData()
    }

    // MARK: - 轻提示

    private func showToast(_ message: String) {
        let toast = UILabel()
        toast.text = message
        toast.font = Theme.bodyFont(13)
        toast.textColor = UIColor.white
        toast.textAlignment = .center
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.78)
        toast.layer.cornerRadius = 14
        toast.layer.masksToBounds = true
        toast.alpha = 0
        toast.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(toast)

        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -60),
            toast.heightAnchor.constraint(equalToConstant: 32),
            toast.widthAnchor.constraint(greaterThanOrEqualToConstant: 120)
        ])

        UIView.animate(withDuration: 0.2, animations: {
            toast.alpha = 1
        }, completion: { _ in
            UIView.animate(withDuration: 0.3, delay: 1.2, options: [], animations: {
                toast.alpha = 0
            }, completion: { _ in
                toast.removeFromSuperview()
            })
        })
    }
}
