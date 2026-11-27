//
//  SettingsViewController.swift
//  随身记单词
//
//  「我的 - 设置」：静态表视图（style: .grouped），固定 3 个分组，行内容写死、不数据驱动。
//
//    分组一「学习偏好」：每日目标 UISlider（实时回显）、自动朗读开关、默认词库分类、循环朗读次数
//    分组二「数据管理」：导出 JSON 备份、从 JSON 文件导入、清空词库
//    分组三「系统信息」：版本号、本地存储占用、关于
//
//  单元格全部用 Auto Layout 自绘，不复用、不依赖 accessoryView 的 frame 布局。
//

import UIKit

final class SettingsViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let tableView = UITableView(frame: .zero, style: .grouped)

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "我的设置"
        setupTableView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        tableView.reloadData()
    }

    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = Theme.background
        tableView.separatorColor = Theme.separator
        tableView.rowHeight = TableViewMetric.automaticDimension
        tableView.estimatedRowHeight = 52
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    // MARK: - UITableViewDataSource

    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0:  return 4      // 学习偏好
        case 1:  return 3      // 数据管理
        default: return 3      // 系统信息
        }
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0:  return "学习偏好"
        case 1:  return "数据管理"
        default: return "系统信息"
        }
    }

    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        switch section {
        case 0:
            return "每日目标会同步到「今日学习」，循环次数作用于卡片与详情页的朗读按钮。"
        case 1:
            return "词库以 JSON 保存在本机 Documents/WordPocket 目录，断网也能正常学习。"
        default:
            return nil
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            return preferenceCell(row: indexPath.row)
        case 1:
            return dataCell(row: indexPath.row)
        default:
            return infoCell(row: indexPath.row)
        }
    }

    // MARK: - 分组一：学习偏好

    private func preferenceCell(row: Int) -> UITableViewCell {
        switch row {
        case 0:
            // 每日目标：UISlider + 实时数值
            let slider = UISlider()
            slider.minimumValue = Float(AppConfig.minDailyGoal)
            slider.maximumValue = Float(AppConfig.maxDailyGoal)
            slider.value = Float(SettingsStore.shared.dailyGoal)
            slider.minimumTrackTintColor = Theme.primary
            slider.maximumTrackTintColor = Theme.separator
            slider.addTarget(self, action: #selector(goalChanged(_:)), for: .valueChanged)

            let valueLabel = UILabel()
            valueLabel.text = "\(SettingsStore.shared.dailyGoal) 个"
            valueLabel.font = UIFont.boldSystemFont(ofSize: 14)
            valueLabel.textColor = Theme.primary
            valueLabel.textAlignment = .right
            valueLabel.tag = 9001
            valueLabel.setContentHuggingPriority(LayoutPriorityCompat.required, for: .horizontal)

            let rowView = makeControlRow(title: "每日学习目标", control: slider, trailing: valueLabel)
            return makeCell(containing: rowView, height: nil)

        case 1:
            // 自动朗读开关
            let toggle = UISwitch()
            toggle.isOn = SettingsStore.shared.autoPlay
            toggle.onTintColor = Theme.primary
            toggle.addTarget(self, action: #selector(autoPlayChanged(_:)), for: .valueChanged)

            let rowView = makeControlRow(title: "进入卡片自动朗读", control: nil, trailing: toggle)
            return makeCell(containing: rowView, height: nil)

        case 2:
            // 默认词库分类
            let control = UISegmentedControl(items: ["四级", "六级", "雅思", "口语"])
            control.tintColor = Theme.primary
            let index = WordCategory.all.index { $0.rawValue == SettingsStore.shared.preferredCategory } ?? 0
            control.selectedSegmentIndex = index
            control.addTarget(self, action: #selector(categoryChanged(_:)), for: .valueChanged)

            let title = makeTitleLabel("默认词库分类")
            let stack = UIStackView(arrangedSubviews: [title, control])
            stack.axis = .vertical
            stack.spacing = 10
            return makeCell(containing: stack, height: nil)

        default:
            // 循环朗读次数
            let stepper = UIStepper()
            stepper.minimumValue = 1
            stepper.maximumValue = 5
            stepper.stepValue = 1
            stepper.value = Double(SettingsStore.shared.loopCount)
            stepper.addTarget(self, action: #selector(stepperChanged(_:)), for: .valueChanged)

            let valueLabel = UILabel()
            valueLabel.text = "\(SettingsStore.shared.loopCount) 次"
            valueLabel.font = UIFont.boldSystemFont(ofSize: 14)
            valueLabel.textColor = Theme.primary
            valueLabel.textAlignment = .right
            valueLabel.tag = 9002
            valueLabel.setContentHuggingPriority(LayoutPriorityCompat.required, for: .horizontal)
            valueLabel.widthAnchor.constraint(equalToConstant: 40).isActive = true

            let rowView = makeControlRow(title: "语音循环朗读次数", control: nil, trailing: stepper, extra: valueLabel)
            return makeCell(containing: rowView, height: nil)
        }
    }

    // MARK: - 分组二：数据管理

    private func dataCell(row: Int) -> UITableViewCell {
        switch row {
        case 0:
            let cell = makeCell(containing: makeValueRow(title: "导出词库 JSON 备份",
                                                        value: "\(WordStore.shared.count) 条"),
                                height: nil)
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
            return cell
        case 1:
            let cell = makeCell(containing: makeValueRow(title: "从 JSON 文件导入词库", value: "自定义格式"),
                                height: nil)
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
            return cell
        default:
            let cell = makeCell(containing: makeValueRow(title: "清空全部词库数据", value: nil, danger: true),
                                height: nil)
            cell.accessoryType = .none
            cell.selectionStyle = .default
            return cell
        }
    }

    // MARK: - 分组三：系统信息

    private func infoCell(row: Int) -> UITableViewCell {
        switch row {
        case 0:
            let cell = makeCell(containing: makeValueRow(title: "版本号", value: "V\(AppConfig.version)"), height: nil)
            cell.selectionStyle = .none
            return cell
        case 1:
            let cell = makeCell(containing: makeValueRow(title: "本地存储占用",
                                                        value: Storage.sizeDescription(of: AppConfig.wordsFileName)),
                                height: nil)
            cell.selectionStyle = .none
            return cell
        default:
            let cell = makeCell(containing: makeValueRow(title: "关于随身记单词", value: nil), height: nil)
            cell.accessoryType = .disclosureIndicator
            cell.selectionStyle = .default
            return cell
        }
    }

    // MARK: - 单元格工厂

    private func makeCell(containing content: UIView, height: CGFloat?) -> UITableViewCell {
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.backgroundColor = Theme.card
        cell.textLabel?.isHidden = true
        content.translatesAutoresizingMaskIntoConstraints = false
        cell.contentView.addSubview(content)
        NSLayoutConstraint.activate([
            content.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
            content.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
            content.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 12),
            content.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -12)
        ])
        if let height = height {
            content.heightAnchor.constraint(equalToConstant: height).isActive = true
        }
        return cell
    }

    private func makeTitleLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = Theme.bodyFont(15)
        label.textColor = Theme.textPrimary
        return label
    }

    private func makeValueRow(title: String, value: String?, danger: Bool = false) -> UIView {
        let titleLabel = makeTitleLabel(title)
        titleLabel.textColor = danger ? Theme.danger : Theme.textPrimary

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = Theme.bodyFont(13)
        valueLabel.textColor = Theme.textSecondary
        valueLabel.textAlignment = .right
        valueLabel.setContentHuggingPriority(LayoutPriorityCompat.required, for: .horizontal)

        let row = UIStackView(arrangedSubviews: [titleLabel, UIView(), valueLabel])
        row.axis = .horizontal
        row.spacing = 8
        row.alignment = .center
        return row
    }

    private func makeControlRow(title: String, control: UIView?, trailing: UIView?, extra: UIView? = nil) -> UIView {
        let titleLabel = makeTitleLabel(title)
        titleLabel.setContentHuggingPriority(LayoutPriorityCompat.required, for: .horizontal)

        var views: [UIView] = [titleLabel, UIView()]
        if let control = control {
            views.append(control)
        }
        if let trailing = trailing {
            views.append(trailing)
        }
        if let extra = extra {
            views.append(extra)
        }

        let row = UIStackView(arrangedSubviews: views)
        row.axis = .horizontal
        row.spacing = 10
        row.alignment = .center

        if let control = control {
            control.setContentHuggingPriority(LayoutPriorityCompat.defaultLow, for: .horizontal)
            control.setContentCompressionResistancePriority(LayoutPriorityCompat.defaultLow, for: .horizontal)
        }
        return row
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if indexPath.section == 1 {
            switch indexPath.row {
            case 0:  exportTapped()
            case 1:  importTapped()
            default: clearTapped()
            }
        } else if indexPath.section == 2 && indexPath.row == 2 {
            navigationController?.pushViewController(AboutViewController(), animated: true)
        }
    }

    // MARK: - 控件响应

    @objc private func goalChanged(_ sender: UISlider) {
        let value = Int((sender.value / 5.0).rounded()) * 5
        SettingsStore.shared.dailyGoal = value
        if let label = tableView.viewWithTag(9001) as? UILabel {
            label.text = "\(value) 个"
        }
    }

    @objc private func autoPlayChanged(_ sender: UISwitch) {
        SettingsStore.shared.autoPlay = sender.isOn
    }

    @objc private func categoryChanged(_ sender: UISegmentedControl) {
        let index = max(min(sender.selectedSegmentIndex, WordCategory.all.count - 1), 0)
        SettingsStore.shared.preferredCategory = WordCategory.all[index].rawValue
    }

    @objc private func stepperChanged(_ sender: UIStepper) {
        let value = Int(sender.value)
        SettingsStore.shared.loopCount = value
        if let label = tableView.viewWithTag(9002) as? UILabel {
            label.text = "\(value) 次"
        }
    }

    // MARK: - 数据管理动作

    private func exportTapped() {
        guard let url = WordStore.shared.exportJSON() else {
            showAlert(title: "导出失败", message: "无法写入备份文件，请检查设备存储空间。")
            return
        }
        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        // iPad 上分享面板以 popover 形式弹出，必须指定锚点，否则会直接崩溃
        if let popover = controller.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
            popover.permittedArrowDirections = []
        }
        present(controller, animated: true, completion: nil)
    }

    private func importTapped() {
        let picker = UIDocumentPickerViewController(documentTypes: ["public.json", "public.text"], in: .import)
        picker.delegate = self
        present(picker, animated: true, completion: nil)
    }

    private func clearTapped() {
        showConfirm(title: "清空词库",
                    message: "将删除全部 \(WordStore.shared.count) 个单词及其学习进度，此操作不可撤销。",
                    confirmTitle: "确认清空",
                    destructive: true) { [weak self] in
            WordStore.shared.removeAll()
            self?.tableView.reloadData()
            self?.showAlert(title: "已清空", message: "词库已重置，可在词库页重新添加单词。")
        }
    }
}

// MARK: - JSON 文件导入

extension SettingsViewController: UIDocumentPickerDelegate {

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentAt url: URL) {
        // 非沙盒路径需要安全作用域访问
        let scoped = url.startAccessingSecurityScopedResource()
        defer {
            if scoped {
                url.stopAccessingSecurityScopedResource()
            }
        }
        do {
            let result = try WordStore.shared.importJSON(from: url)
            tableView.reloadData()
            showAlert(title: "导入完成",
                      message: "成功导入 \(result.added) 个单词，跳过 \(result.skipped) 个重复项。")
        } catch let error as WordStore.ImportError {
            showAlert(title: "导入失败", message: error.message)
        } catch {
            showAlert(title: "导入失败", message: "文件读取错误：\(error.localizedDescription)")
        }
    }
}
