//
//  Extensions.swift
//  随身记单词
//
//  轻量工具扩展：字符串、日期、颜色、UIKit 常用布局封装。
//

import Foundation
import UIKit

// MARK: - String

extension String {

    /// 去掉首尾空白与换行
    func trimmed() -> String {
        return trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isBlank: Bool {
        return trimmed().isEmpty
    }

    /// 取首字母（大写），用于 A-Z 分组与侧边索引
    var firstLetter: String {
        #if swift(>=4.0)
        guard let ch = self.first else { return "#" }
        #else
        guard let ch = self.characters.first else { return "#" }
        #endif
        let letter = String(ch).uppercased()
        if letter >= "A" && letter <= "Z" {
            return letter
        }
        return "#"
    }

    /// 字符数量（Swift 3 与 Swift 4+ 的统一写法）
    var characterCount: Int {
        #if swift(>=4.0)
        return self.count
        #else
        return self.characters.count
        #endif
    }

    /// 是否包含子串（兼容 Swift 3 / Swift 4+ 的 contains 签名差异）
    func includes(_ text: String) -> Bool {
        return range(of: text) != nil
    }

    /// 转成合法的 JSON 文件名
    var fileNameSafe: String {
        let invalid = CharacterSet(charactersIn: "\\/:*?\"<>| ")
        return components(separatedBy: invalid).joined(separator: "_")
    }
}

// MARK: - Date

extension Date {

    /// yyyy-MM-dd 日期键，用于学习记录按天归档
    var dayKey: String {
        return Date.dayFormatter.string(from: self)
    }

    static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    static func from(dayKey: String) -> Date? {
        return Date.dayFormatter.date(from: dayKey)
    }

    /// 距离今天的天数差（正数表示未来）
    func days(from date: Date) -> Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)
        let end = calendar.startOfDay(for: self)
        let components = calendar.dateComponents([.day], from: start, to: end)
        return components.day ?? 0
    }
}

// MARK: - UIColor

extension UIColor {

    convenience init(hex: UInt32, alpha: CGFloat = 1.0) {
        let red = CGFloat((hex & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((hex & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(hex & 0x0000FF) / 255.0
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}

// MARK: - UIView

extension UIView {

    /// 批量添加子视图并统一关闭 autoresizing 转换
    func addSubviews(_ views: UIView...) {
        for view in views {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
    }

    /// 一行代码给视图加圆角
    func roundCorners(_ radius: CGFloat) {
        layer.cornerRadius = radius
        layer.masksToBounds = true
    }

    /// 生成纯色图片，常用于 UIButton 背景
    static func image(with color: UIColor, size: CGSize = CGSize(width: 1, height: 1)) -> UIImage {
        UIGraphicsBeginImageContext(size)
        color.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: size.width, height: size.height))
        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return image
    }
}

// MARK: - UIViewController

extension UIViewController {

    /// 统一风格的提示框
    func showAlert(title: String, message: String, confirmTitle: String = "好的", completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: confirmTitle, style: .default, handler: { _ in
            completion?()
        }))
        present(alert, animated: true, completion: nil)
    }

    /// 二次确认
    func showConfirm(title: String, message: String, confirmTitle: String = "确定", destructive: Bool = false, onConfirm: @escaping () -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: confirmTitle, style: destructive ? .destructive : .default, handler: { _ in
            onConfirm()
        }))
        present(alert, animated: true, completion: nil)
    }

    /// 收起键盘
    func dismissKeyboard() {
        view.endEditing(true)
    }
}

// MARK: - UITextField

extension UITextField {

    /// 生成登录/表单页统一样式的输入框
    static func make(placeholder: String, secure: Bool = false) -> UITextField {
        let field = UITextField()
        field.placeholder = placeholder
        field.isSecureTextEntry = secure
        field.font = Theme.bodyFont(16)
        field.textColor = Theme.textPrimary
        field.backgroundColor = Theme.background
        field.layer.cornerRadius = Theme.controlCorner
        field.layer.borderWidth = 1.0
        field.layer.borderColor = Theme.separator.cgColor
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        field.leftViewMode = .always
        field.clearButtonMode = .whileEditing
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        return field
    }
}
