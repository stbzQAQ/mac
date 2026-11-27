//
//  SettingsViewController.swift
//  随身记单词
//
//  「我的 - 设置」：纯静态表视图。
//  界面在 Settings.storyboard 中搭建：UITableViewController，Content = Static Cells，
//  固定 3 个分组、行全部写死，不实现 numberOfRows / cellForRow 等数据源方法。
//
//    分组一「学习偏好」：每日目标 UISlider（实时回显）、自动朗读开关、默认词库分类、循环朗读次数
//    分组二「数据管理」：导出 JSON 备份、从 JSON 文件导入、清空词库
//    分组三「系统信息」：版本号、本地存储占用、关于
//
//  代码只负责：把设置值回填到控件、响应控件事件、处理行点击。
//

import UIKit

final class SettingsViewController: UITableViewController {

    /// 从 Settings.storyboard 创建（静态单元格只能来自 Storyboard）
    static func instantiate() -> SettingsViewController {
        let storyboard = UIStoryboard(name: "Settings", bundle: nil)
        return storyboard.instantiateViewController(withIdentifier: "SettingsViewController") as! SettingsViewController
    }

    // MARK: - 分组一：学习偏好
    @IBOutlet weak var goalSlider: UISlider!
    @IBOutlet weak var goalValueLabel: UILabel!
    @IBOutlet weak var autoPlaySwitch: UISwitch!
    @IBOutlet weak var categoryControl: UISegmentedControl!
    @IBOutlet weak var loopStepper: UIStepper!
    @IBOutlet weak var loopValueLabel: UILabel!

    // MARK: - 分组二：数据管理
    @IBOutlet weak var exportCountLabel: UILabel!
    @IBOutlet weak var clearTitleLabel: UILabel!

    // MARK: - 分组三：系统信息
    @IBOutlet weak var versionLabel: UILabel!
    @IBOutlet weak var storageLabel: UILabel!

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "我的设置"
        tableView.backgroundColor = Theme.background
        tableView.separatorColor = Theme.separator
        goalSlider.minimumValue = Float(AppConfig.minDailyGoal)
        goalSlider.maximumValue = Float(AppConfig.maxDailyGoal)
        goalSlider.minimumTrackTintColor = Theme.primary
        goalSlider.maximumTrackTintColor = Theme.separator
        autoPlaySwitch.onTintColor = Theme.primary
        categoryControl.tintColor = Theme.primary
        goalValueLabel.textColor = Theme.primary
        loopValueLabel.textColor = Theme.primary
        clearTitleLabel.textColor = Theme.danger
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshValues()
    }

    /// 把当前设置和数据状态回填到静态单元格里的控件
    fileprivate func refreshValues() {
        let settings = SettingsStore.shared
        goalSlider.value = Float(settings.dailyGoal)
        goalValueLabel.text = "\(settings.dailyGoal) 个"
        autoPlaySwitch.isOn = settings.autoPlay
        categoryControl.selectedSegmentIndex = WordCategory.all.index { $0.rawValue == settings.preferredCategory } ?? 0
        loopStepper.value = Double(settings.loopCount)
        loopValueLabel.text = "\(settings.loopCount) 次"
        exportCountLabel.text = "\(WordStore.shared.count) 条"
        versionLabel.text = "V\(AppConfig.version)"
        storageLabel.text = Storage.sizeDescription(of: AppConfig.wordsFileName)
    }

    // MARK: - 单元格背景（静态单元格同样走这个回调）

    override func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cell.backgroundColor = Theme.card
    }

    // MARK: - UITableViewDelegate

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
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

    @IBAction func goalChanged(_ sender: UISlider) {
        let value = Int((sender.value / 5.0).rounded()) * 5
        SettingsStore.shared.dailyGoal = value
        goalValueLabel.text = "\(value) 个"
    }

    @IBAction func autoPlayChanged(_ sender: UISwitch) {
        SettingsStore.shared.autoPlay = sender.isOn
    }

    @IBAction func categoryChanged(_ sender: UISegmentedControl) {
        let index = max(min(sender.selectedSegmentIndex, WordCategory.all.count - 1), 0)
        SettingsStore.shared.preferredCategory = WordCategory.all[index].rawValue
    }

    @IBAction func stepperChanged(_ sender: UIStepper) {
        let value = Int(sender.value)
        SettingsStore.shared.loopCount = value
        loopValueLabel.text = "\(value) 次"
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
            self?.refreshValues()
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
            refreshValues()
            showAlert(title: "导入完成",
                      message: "成功导入 \(result.added) 个单词，跳过 \(result.skipped) 个重复项。")
        } catch let error as WordStore.ImportError {
            showAlert(title: "导入失败", message: error.message)
        } catch {
            showAlert(title: "导入失败", message: "文件读取错误：\(error.localizedDescription)")
        }
    }
}
