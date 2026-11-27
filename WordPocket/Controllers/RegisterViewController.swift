//
//  RegisterViewController.swift
//  随身记单词
//
//  注册页：校验用户名长度、密码强度与两次输入一致性，注册成功后自动登录。
//

import UIKit

final class RegisterViewController: UIViewController, UITextFieldDelegate {

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let headerLabel = UILabel()
    private let tipLabel = UILabel()
    private let usernameField = UITextField.make(placeholder: "用户名（3 ~ 16 个字符）")
    private let passwordField = UITextField.make(placeholder: "密码（至少 6 位）", secure: true)
    private let confirmField = UITextField.make(placeholder: "再次输入密码", secure: true)
    private let registerButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "注册账号"
        setupUI()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        headerLabel.text = "创建你的学习账号"
        headerLabel.font = Theme.titleFont(24)
        headerLabel.textColor = Theme.textPrimary

        tipLabel.text = "注册后可在「我的」中查看学习统计与错题本，数据保存在本机。"
        tipLabel.font = Theme.bodyFont(13)
        tipLabel.textColor = Theme.textSecondary
        tipLabel.numberOfLines = 0

        [usernameField, passwordField, confirmField].forEach {
            $0.delegate = self
            $0.heightAnchor.constraint(equalToConstant: 48).isActive = true
        }
        usernameField.returnKeyType = .next
        passwordField.returnKeyType = .next
        confirmField.returnKeyType = .done

        Theme.applyPrimaryButtonStyle(to: registerButton)
        registerButton.setTitle("注册并登录", for: .normal)
        registerButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        registerButton.addTarget(self, action: #selector(registerTapped), for: .touchUpInside)

        let gap = UIView()
        gap.translatesAutoresizingMaskIntoConstraints = false
        gap.heightAnchor.constraint(equalToConstant: 18).isActive = true

        let stack = UIStackView(arrangedSubviews: [headerLabel, tipLabel, gap, usernameField, passwordField, confirmField, registerButton])
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 28),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -28)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        view.addGestureRecognizer(tap)
    }

    @objc private func backgroundTapped() {
        dismissKeyboard()
    }

    @objc private func registerTapped() {
        dismissKeyboard()
        let result = UserStore.shared.register(username: usernameField.text ?? "",
                                                password: passwordField.text ?? "",
                                                confirm: confirmField.text ?? "")
        switch result {
        case .success(let user):
            showAlert(title: "注册成功", message: "已为你创建账号 \(user.username)，开始今天的学习吧！") {
                AppRouter.showMain()
            }
        case .failure(let message):
            showAlert(title: "注册失败", message: message)
        }
    }

    // MARK: - UITextFieldDelegate

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameField {
            passwordField.becomeFirstResponder()
        } else if textField == passwordField {
            confirmField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            registerTapped()
        }
        return true
    }
}
