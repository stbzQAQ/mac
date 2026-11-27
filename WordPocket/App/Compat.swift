//
//  Compat.swift
//  随身记单词
//
//  版本兼容层：
//  本工程按 Swift 3.0 的语法与 API 习惯编写（不使用 Codable、SwiftUI、async/await），
//  同时通过 #if swift(...) 兼容 Swift 4/5 编译器，保证在新版 Xcode 的模拟器上也能直接运行。
//
//  若课程要求严格使用 Xcode 8 + Swift 3.0，只需把 Build Setting 中的
//  SWIFT_VERSION 改回 3.0，本文件会自动走 Swift 3 分支，无需修改任何业务代码。
//

import UIKit
import AVFoundation

// MARK: - 富文本属性键

#if swift(>=4.2)
typealias AttributeDictionary = [NSAttributedString.Key: Any]
#elseif swift(>=4.0)
typealias AttributeDictionary = [NSAttributedStringKey: Any]
#else
typealias AttributeDictionary = [String: Any]
#endif

/// 启动参数类型（Swift 4.2 起 UIApplicationLaunchOptionsKey 改名为 UIApplication.LaunchOptionsKey）
#if swift(>=4.2)
typealias LaunchOptionsDictionary = [UIApplication.LaunchOptionsKey: Any]
#else
typealias LaunchOptionsDictionary = [UIApplicationLaunchOptionsKey: Any]
#endif

enum TextAttribute {
    #if swift(>=4.2)
    static let font = NSAttributedString.Key.font
    static let foregroundColor = NSAttributedString.Key.foregroundColor
    static let paragraphStyle = NSAttributedString.Key.paragraphStyle
    #elseif swift(>=4.0)
    static let font = NSAttributedStringKey.font
    static let foregroundColor = NSAttributedStringKey.foregroundColor
    static let paragraphStyle = NSAttributedStringKey.paragraphStyle
    #else
    static let font = NSFontAttributeName
    static let foregroundColor = NSForegroundColorAttributeName
    static let paragraphStyle = NSParagraphStyleAttributeName
    #endif
}

/// 文本绘制工具：屏蔽 NSString 绘制方法在不同 Swift 版本下的签名差异
enum TextPainter {

    static func size(of text: String, attributes: AttributeDictionary) -> CGSize {
        #if swift(>=4.0)
        return (text as NSString).size(withAttributes: attributes)
        #else
        return (text as NSString).size(attributes: attributes)
        #endif
    }

    static func draw(_ text: String, at point: CGPoint, attributes: AttributeDictionary) {
        (text as NSString).draw(at: point, withAttributes: attributes)
    }

    static func draw(_ text: String, in rect: CGRect, attributes: AttributeDictionary) {
        (text as NSString).draw(in: rect, withAttributes: attributes)
    }
}

// MARK: - 图片编码

enum ImageCoder {

    /// 输出 PNG 数据（兼容新旧 SDK）
    static func pngData(from image: UIImage) -> Data? {
        #if swift(>=4.2)
        return image.pngData()
        #else
        return UIImagePNGRepresentation(image)
        #endif
    }

    static func jpegData(from image: UIImage, quality: CGFloat = 0.9) -> Data? {
        #if swift(>=4.2)
        return image.jpegData(compressionQuality: quality)
        #else
        return UIImageJPEGRepresentation(image, quality)
        #endif
    }
}

// MARK: - 自动行高

enum TableViewMetric {

    /// 自适应行高常量
    static var automaticDimension: CGFloat {
        #if swift(>=4.2)
        return UITableView.automaticDimension
        #else
        return UITableViewAutomaticDimension
        #endif
    }

    /// 左滑删除的编辑样式（Swift 4.2 起枚举被嵌套进 UITableViewCell）
    #if swift(>=4.2)
    typealias EditingStyle = UITableViewCell.EditingStyle
    #else
    typealias EditingStyle = UITableViewCellEditingStyle
    #endif
}

// MARK: - UIKit 控件工厂

enum UIKitCompat {

    /// 灰色加载指示器（init(activityIndicatorStyle:) 在 Swift 4.2 改名为 init(style:)）
    static func makeIndicator() -> UIActivityIndicatorView {
        #if swift(>=4.2)
        return UIActivityIndicatorView(style: .gray)
        #else
        return UIActivityIndicatorView(activityIndicatorStyle: .gray)
        #endif
    }

    /// 进度条（init(progressViewStyle:) 在 Swift 4.2 改名为 init(style:)）
    static func makeProgressView() -> UIProgressView {
        #if swift(>=4.2)
        return UIProgressView(style: .default)
        #else
        return UIProgressView(progressViewStyle: .default)
        #endif
    }
}

// MARK: - 音频会话

enum AudioCompat {

    /// 播放类别（允许静音键下朗读）
    static func configurePlaybackSession() throws {
        let session = AVAudioSession.sharedInstance()
        #if swift(>=4.2)
        // Xcode 10+ 的 SDK 中 setCategory(_:with:) 在 Swift 里不可用，改用 iOS 10 起就有的 mode/options 版本
        try session.setCategory(.playback, mode: .default, options: .duckOthers)
        #else
        try session.setCategory(AVAudioSessionCategoryPlayback, with: .duckOthers)
        #endif
        try session.setActive(true)
    }
}

// MARK: - 枚举改名（Swift 4.2 起嵌套进所属类型）

#if swift(>=4.2)
typealias CellStyleCompat = UITableViewCell.CellStyle
typealias AnimationOptionsCompat = UIView.AnimationOptions
#else
typealias CellStyleCompat = UITableViewCellStyle
typealias AnimationOptionsCompat = UIViewAnimationOptions
#endif

// MARK: - 布局优先级（Swift 4 起改为 UILayoutPriority 结构体）

enum LayoutPriorityCompat {
    #if swift(>=4.0)
    static let required = UILayoutPriority.required
    static let defaultLow = UILayoutPriority.defaultLow
    #else
    static let required = UILayoutPriorityRequired
    static let defaultLow = UILayoutPriorityDefaultLow
    #endif
}
