//
//  Theme.swift
//  随身记单词
//
//  视觉规范：颜色、字号、圆角、阴影统一由 Theme 提供，避免各页面硬编码。
//

import UIKit

struct Theme {

    // MARK: - 颜色

    static let primary = UIColor(red: 0.24, green: 0.47, blue: 0.96, alpha: 1.0)
    static let primaryDark = UIColor(red: 0.16, green: 0.33, blue: 0.78, alpha: 1.0)
    static let accent = UIColor(red: 1.00, green: 0.62, blue: 0.18, alpha: 1.0)
    static let danger = UIColor(red: 0.92, green: 0.30, blue: 0.30, alpha: 1.0)
    static let success = UIColor(red: 0.18, green: 0.68, blue: 0.44, alpha: 1.0)

    static let background = UIColor(red: 0.96, green: 0.97, blue: 0.99, alpha: 1.0)
    static let card = UIColor.white
    static let separator = UIColor(red: 0.90, green: 0.91, blue: 0.94, alpha: 1.0)
    static let textPrimary = UIColor(red: 0.13, green: 0.15, blue: 0.20, alpha: 1.0)
    static let textSecondary = UIColor(red: 0.46, green: 0.49, blue: 0.56, alpha: 1.0)

    // MARK: - 尺寸

    static let cardCorner: CGFloat = 16.0
    static let controlCorner: CGFloat = 10.0
    static let pagePadding: CGFloat = 20.0
    static let sectionGap: CGFloat = 18.0

    // MARK: - 字体

    static func titleFont(_ size: CGFloat = 22) -> UIFont {
        return UIFont.boldSystemFont(ofSize: size)
    }

    static func bodyFont(_ size: CGFloat = 15) -> UIFont {
        return UIFont.systemFont(ofSize: size)
    }

    static func monoFont(_ size: CGFloat = 15) -> UIFont {
        return UIFont(name: "Menlo", size: size) ?? UIFont.systemFont(ofSize: size)
    }

    // MARK: - 通用样式

    /// 给任意视图加卡片样式（白底、圆角、轻阴影）
    static func applyCardStyle(to view: UIView) {
        view.backgroundColor = card
        view.layer.cornerRadius = cardCorner
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.06
        view.layer.shadowRadius = 10.0
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
    }

    /// 主按钮样式
    static func applyPrimaryButtonStyle(to button: UIButton) {
        button.backgroundColor = primary
        button.setTitleColor(UIColor.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 17)
        button.layer.cornerRadius = controlCorner
        button.layer.masksToBounds = true
    }

    /// 次按钮样式
    static func applySecondaryButtonStyle(to button: UIButton) {
        button.backgroundColor = UIColor.white
        button.setTitleColor(primary, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16)
        button.layer.cornerRadius = controlCorner
        button.layer.borderWidth = 1.0
        button.layer.borderColor = primary.withAlphaComponent(0.4).cgColor
        button.layer.masksToBounds = true
    }
}
