//
//  ForgotPasswordViewController.swift
//  随身记单词
//
//  找回密码：校验用户名存在后直接重置本地密码（离线场景下的演示实现）。
//

import UIKit

final class ForgotPasswordViewController: UIViewController, UITextFieldDelegate {

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let usernameField = UITextField.make(placeholder: "请输入注册时的用户名")
    private let passwordField = UITextField.make(placeholder: "新密码（至少 6 位）", secure: true)
    private let confirmField = UITextField.make(placeholder: "确认新密码", secure: true)
    private let submitButton = UIButton(type: .system)
    private let tipLabel = UILabel()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        title = "找回密码"
        setupUI()
    }

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        tipLabel.text = "本地账号不依赖短信验证，输入用户名即可重置密码。若忘记用户名，可用管理员账号在设置页协助重置。"
        tipLabel.font = Theme.bodyFont(13)
        tipLabel.textColor = Theme.textSecondary
        tipLabel.numberOfLines = 0

        [usernameField, passwordField, confirmField].forEach {
            $0.delegate = self
            $0.heightAnchor.constraint(equalToConstant: 48).isActive = true
        }

        Theme.applyPrimaryButtonStyle(to: submitButton)
        submitButton.setTitle("重置密码", for: .normal)
        submitButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
        submitButton.addTarget(self, action: #selector(submitTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [tipLabel, usernameField, passwordField, confirmField, submitButton])
        stack.axis = .vertical
        stack.spacing = 16
        stack.setCustomSpacing(24, after: tipLabel)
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
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -28)
        ])
    }

    @objc private func submitTapped() {
        dismissKeyboard()
        let result = UserStore.shared.resetPassword(username: usernameField.text ?? "",
                                                    newPassword: passwordField.text ?? "",
                                                    confirm: confirmField.text ?? "")
        switch result {
        case .success:
            showAlert(title: "重置成功", message: "请使用新密码登录") { [weak self] in
                _ = self?.navigationController?.popViewController(animated: true)
            }
        case .failure(let message):
            showAlert(title: "重置失败", message: message)
        }
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameField {
            passwordField.becomeFirstResponder()
        } else if textField == passwordField {
            confirmField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            submitTapped()
        }
        return true
    }
}
