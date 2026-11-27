//
//  LoginViewController.swift
//  随身记单词
//
//  登录页：普通用户 / 系统管理员共用入口，支持跳转注册与找回密码。
//

import UIKit

final class LoginViewController: UIViewController, UITextFieldDelegate {

    // MARK: - 子视图

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let logoLabel = UILabel()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let usernameField = UITextField.make(placeholder: "请输入用户名")
    private let passwordField = UITextField.make(placeholder: "请输入密码", secure: true)
    private let loginButton = UIButton(type: .system)
    private let registerButton = UIButton(type: .system)
    private let forgotButton = UIButton(type: .system)
    private let hintLabel = UILabel()
    private let loadingView = UIKitCompat.makeIndicator()

    // MARK: - 生命周期

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        navigationItem.title = "登录"
        setupUI()
        setupActions()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    // MARK: - UI

    private func setupUI() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)

        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        logoLabel.text = "📖"
        logoLabel.font = UIFont.systemFont(ofSize: 56)
        logoLabel.textAlignment = .center

        titleLabel.text = AppConfig.appName
        titleLabel.font = Theme.titleFont(28)
        titleLabel.textColor = Theme.textPrimary
        titleLabel.textAlignment = .center

        subtitleLabel.text = "每天 20 个词，把碎片时间用起来"
        subtitleLabel.font = Theme.bodyFont(14)
        subtitleLabel.textColor = Theme.textSecondary
        subtitleLabel.textAlignment = .center

        usernameField.returnKeyType = .next
        usernameField.delegate = self
        usernameField.heightAnchor.constraint(equalToConstant: 48).isActive = true
        passwordField.returnKeyType = .done
        passwordField.delegate = self
        passwordField.heightAnchor.constraint(equalToConstant: 48).isActive = true

        Theme.applyPrimaryButtonStyle(to: loginButton)
        loginButton.setTitle("登 录", for: .normal)
        loginButton.heightAnchor.constraint(equalToConstant: 48).isActive = true

        registerButton.setTitle("注册新账号", for: .normal)
        registerButton.setTitleColor(Theme.primary, for: .normal)
        registerButton.titleLabel?.font = Theme.bodyFont(15)
        registerButton.heightAnchor.constraint(equalToConstant: 36).isActive = true

        forgotButton.setTitle("忘记密码？", for: .normal)
        forgotButton.setTitleColor(Theme.textSecondary, for: .normal)
        forgotButton.titleLabel?.font = Theme.bodyFont(13)
        forgotButton.heightAnchor.constraint(equalToConstant: 28).isActive = true

        hintLabel.text = "演示账号：admin / admin123（系统管理员）"
        hintLabel.font = Theme.bodyFont(12)
        hintLabel.textColor = Theme.textSecondary
        hintLabel.textAlignment = .center
        hintLabel.numberOfLines = 0

        loadingView.hidesWhenStopped = true

        let gap1 = makeGap(6)
        let gap2 = makeGap(26)
        let gap3 = makeGap(4)

        let stack = UIStackView(arrangedSubviews: [
            logoLabel, gap1, titleLabel, gap3, subtitleLabel, gap2,
            usernameField, passwordField, loginButton, registerButton, forgotButton,
            loadingView, hintLabel
        ])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .fill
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

            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -28),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 72),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40)
        ])

        let tap = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        view.addGestureRecognizer(tap)
    }

    /// 固定高度的空白占位（兼容 iOS 9/10，不使用 iOS 11 的 setCustomSpacing）
    private func makeGap(_ height: CGFloat) -> UIView {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.heightAnchor.constraint(equalToConstant: height).isActive = true
        return view
    }

    private func setupActions() {
        loginButton.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(registerTapped), for: .touchUpInside)
        forgotButton.addTarget(self, action: #selector(forgotTapped), for: .touchUpInside)
    }

    // MARK: - 事件

    @objc private func backgroundTapped() {
        dismissKeyboard()
    }

    @objc private func loginTapped() {
        dismissKeyboard()
        loadingView.startAnimating()
        loginButton.isEnabled = false

        // 让登录校验有一次明确的异步反馈
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            guard let strongSelf = self else { return }
            strongSelf.loadingView.stopAnimating()
            strongSelf.loginButton.isEnabled = true

            let result = UserStore.shared.login(username: strongSelf.usernameField.text ?? "",
                                                password: strongSelf.passwordField.text ?? "")
            switch result {
            case .success(let user):
                strongSelf.showAlert(title: "登录成功",
                                     message: "欢迎回来，\(user.username)（\(user.roleType.title)）") {
                    AppRouter.showMain()
                }
            case .failure(let message):
                strongSelf.showAlert(title: "登录失败", message: message)
            }
        }
    }

    @objc private func registerTapped() {
        navigationController?.pushViewController(RegisterViewController(), animated: true)
    }

    @objc private func forgotTapped() {
        navigationController?.pushViewController(ForgotPasswordViewController(), animated: true)
    }

    // MARK: - UITextFieldDelegate

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameField {
            passwordField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
            loginTapped()
        }
        return true
    }
}
