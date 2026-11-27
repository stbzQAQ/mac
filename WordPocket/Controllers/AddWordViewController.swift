//
//  AddWordViewController.swift
//  随身记单词
//
//  添加单词页（模态弹窗）：
//  - 支持联网查词：URLSession + UIActivityIndicatorView 加载动画
//  - 弱网提示 / 断网切换手动添加模式 / UIAlertController 异常处理
//  - 重复添加校验，避免词库出现重复词
//  - 页面 deinit 时取消请求，防止内存泄漏
//

import UIKit

final class AddWordViewController: UIViewController, UITextFieldDelegate {

    /// 保存成功后回调词库页刷新
    var onSaved: (() -> Void)?

    // MARK: - 子视图

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private let spellingField = UITextField.make(placeholder: "单词拼写，如 abandon")
    private let lookupButton = UIButton(type: .system)
    private let loadingIndicator = UIKitCompat.makeIndicator()
    private let statusLabel = UILabel()

    private let phoneticField = UITextField.make(placeholder: "音标，如 /əˈbændən/")
    private let meaningField = UITextField.make(placeholder: "中文释义，如 v. 放弃")
    private let exampleField = UITextField.make(placeholder: "例句（选填）")
    private let levelControl = UISegmentedControl(items: ["简单", "中等", "困难"])
    private let categoryControl = UISegmentedControl(items: WordCategory.allTitles)
    private let saveButton = UIButton(type: .system)

    private var isLoading = false

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "添加单词"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "取消", style: .plain, target: self, action: #selector(cancelTapped))
        setupUI()
        updateStatus("输入单词后可点击「联网查询」自动填充音标与释义", color: Theme.textSecondary)
    }

    deinit {
        // 关键：页面销毁时取消未完成的请求，避免回调持有已释放的控制器
        DictionaryService.shared.cancel()
    }

    // MARK: - UI

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .onDrag   // 下拉收起键盘，避免键盘挡住「保存到词库」
        view.addSubview(scrollView)

        contentStack.axis = .vertical
        contentStack.spacing = 12
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)

        spellingField.delegate = self
        spellingField.returnKeyType = .search
        spellingField.autocapitalizationType = .none
        spellingField.heightAnchor.constraint(equalToConstant: 48).isActive = true

        lookupButton.setTitle("联网查询音标与释义", for: .normal)
        lookupButton.setTitleColor(Theme.primary, for: .normal)
        lookupButton.titleLabel?.font = Theme.bodyFont(15)
        lookupButton.layer.borderWidth = 1
        lookupButton.layer.borderColor = Theme.primary.withAlphaComponent(0.4).cgColor
        lookupButton.layer.cornerRadius = Theme.controlCorner
        lookupButton.heightAnchor.constraint(equalToConstant: 40).isActive = true
        lookupButton.addTarget(self, action: #selector(lookupTapped), for: .touchUpInside)

        loadingIndicator.hidesWhenStopped = true

        statusLabel.font = Theme.bodyFont(12)
        statusLabel.numberOfLines = 0

        let lookupRow = UIStackView(arrangedSubviews: [lookupButton, loadingIndicator])
        lookupRow.axis = .horizontal
        lookupRow.spacing = 10
        lookupRow.alignment = .center

        let sectionTitle1 = makeSectionTitle("单词信息")
        let sectionTitle2 = makeSectionTitle("难度与分类（星级标识）")

        phoneticField.delegate = self
        phoneticField.heightAnchor.constraint(equalToConstant: 48).isActive = true
        meaningField.delegate = self
        meaningField.heightAnchor.constraint(equalToConstant: 48).isActive = true
        exampleField.delegate = self
        exampleField.heightAnchor.constraint(equalToConstant: 48).isActive = true

        levelControl.selectedSegmentIndex = 0
        levelControl.tintColor = Theme.primary
        levelControl.heightAnchor.constraint(equalToConstant: 32).isActive = true

        categoryControl.selectedSegmentIndex = 0
        categoryControl.tintColor = Theme.primary
        categoryControl.heightAnchor.constraint(equalToConstant: 32).isActive = true

        Theme.applyPrimaryButtonStyle(to: saveButton)
        saveButton.setTitle("保存到词库", for: .normal)
        saveButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)

        contentStack.addArrangedSubview(sectionTitle1)
        contentStack.addArrangedSubview(spellingField)
        contentStack.addArrangedSubview(lookupRow)
        contentStack.addArrangedSubview(statusLabel)
        contentStack.addArrangedSubview(phoneticField)
        contentStack.addArrangedSubview(meaningField)
        contentStack.addArrangedSubview(exampleField)
        contentStack.addArrangedSubview(sectionTitle2)
        contentStack.addArrangedSubview(levelControl)
        contentStack.addArrangedSubview(categoryControl)
        contentStack.addArrangedSubview(saveButton)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -30),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40)
        ])
    }

    private func makeSectionTitle(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFont.boldSystemFont(ofSize: 13)
        label.textColor = Theme.textSecondary
        return label
    }

    private func updateStatus(_ text: String, color: UIColor) {
        statusLabel.text = text
        statusLabel.textColor = color
    }

    // MARK: - 联网查询

    @objc private func lookupTapped() {
        let keyword = (spellingField.text ?? "").trimmed()
        guard !keyword.isEmpty else {
            showAlert(title: "提示", message: "请先输入要查询的单词")
            return
        }
        guard !isLoading else { return }

        isLoading = true
        loadingIndicator.startAnimating()
        lookupButton.isEnabled = false
        updateStatus("正在联网获取「\(keyword)」的音标与释义…", color: Theme.primary)

        DictionaryService.shared.lookup(word: keyword) { [weak self] result in
            guard let strongSelf = self else { return }
            strongSelf.isLoading = false
            strongSelf.loadingIndicator.stopAnimating()
            strongSelf.lookupButton.isEnabled = true

            switch result {
            case .success(let entry):
                if !entry.phonetic.isEmpty {
                    strongSelf.phoneticField.text = entry.phonetic
                }
                if !entry.meaning.isEmpty {
                    strongSelf.meaningField.text = entry.meaning
                }
                if !entry.example.isEmpty {
                    strongSelf.exampleField.text = entry.example
                }
                strongSelf.updateStatus("✅ 已获取远端数据，可手动调整后保存", color: Theme.success)

            case .failure(let error):
                // 断网/超时统一降级为手动添加模式，不阻断流程
                strongSelf.updateStatus("⚠️ \(error.message)", color: Theme.danger)
                if error == .noNetwork {
                    strongSelf.showAlert(title: "网络不可用",
                                         message: "已切换为手动添加模式，你可以直接填写音标和释义后保存。")
                } else if error == .notFound {
                    strongSelf.showAlert(title: "未收录",
                                         message: "公开词典中没有找到「\(keyword)」，请手动补充释义。")
                } else if error == .cancelled {
                    strongSelf.updateStatus("请求已取消", color: Theme.textSecondary)
                } else {
                    strongSelf.showAlert(title: "查询失败", message: error.message)
                }
            }
        }
    }

    // MARK: - 保存

    @objc private func saveTapped() {
        dismissKeyboard()
        let spelling = (spellingField.text ?? "").trimmed()
        guard !spelling.isEmpty else {
            showAlert(title: "无法保存", message: "单词拼写不能为空")
            return
        }
        guard let meaning = meaningField.text?.trimmed(), !meaning.isEmpty else {
            showAlert(title: "无法保存", message: "请填写中文释义")
            return
        }
        // 重复添加异常场景
        guard !WordStore.shared.contains(spelling: spelling) else {
            showAlert(title: "重复添加", message: "词库中已存在「\(spelling)」，请勿重复添加。")
            return
        }

        let word = Word(spelling: spelling,
                        phonetic: (phoneticField.text ?? "").trimmed(),
                        meaning: meaning,
                        example: (exampleField.text ?? "").trimmed(),
                        level: levelControl.selectedSegmentIndex + 1,
                        category: WordCategory.all[max(categoryControl.selectedSegmentIndex, 0)].rawValue)

        let added = WordStore.shared.add(word)
        if added {
            onSaved?()
            dismiss(animated: true, completion: nil)
        } else {
            showAlert(title: "重复添加", message: "词库中已存在「\(spelling)」。")
        }
    }

    @objc private func cancelTapped() {
        DictionaryService.shared.cancel()
        dismiss(animated: true, completion: nil)
    }

    // MARK: - UITextFieldDelegate

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == spellingField {
            lookupTapped()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }
}
