//
//  IconFactory.swift
//  随身记单词
//
//  图标工厂：工程不依赖任何图片素材，用 Core Graphics 现画图标，
//  保证 clone 下来即可编译，同时避免 SF Symbols（iOS 13+）的兼容问题。
//

import UIKit

struct IconFactory {

    /// 把字符（emoji 或文字）渲染成固定尺寸的图片，用于 TabBar / 按钮
    static func image(with text: String,
                      size: CGSize = CGSize(width: 26, height: 26),
                      font: UIFont = UIFont.systemFont(ofSize: 20)) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let attributes: AttributeDictionary = [
            TextAttribute.font: font,
            TextAttribute.paragraphStyle: paragraph
        ]
        let textSize = TextPainter.size(of: text, attributes: attributes)
        let rect = CGRect(x: 0,
                          y: (size.height - textSize.height) / 2.0,
                          width: size.width,
                          height: textSize.height)
        TextPainter.draw(text, in: rect, attributes: attributes)
        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return image.withRenderingMode(.alwaysOriginal)
    }

    /// 五角星图片（实心 / 空心），UIImageView 星级标识直接使用
    static func star(filled: Bool, size: CGFloat = 14, color: UIColor = Theme.accent) -> UIImage {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        UIGraphicsBeginImageContextWithOptions(rect.size, false, 0)
        let path = starPath(in: rect)
        if filled {
            color.setFill()
            path.fill()
        } else {
            color.withAlphaComponent(0.35).setStroke()
            path.lineWidth = 1.0
            path.stroke()
        }
        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return image
    }

    /// 标准五角星贝塞尔路径
    private static func starPath(in rect: CGRect) -> UIBezierPath {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outerRadius = rect.width / 2.0
        let innerRadius = outerRadius * 0.42
        let path = UIBezierPath()
        let points = 5
        for index in 0..<(points * 2) {
            let radius = index % 2 == 0 ? outerRadius : innerRadius
            let angle = -CGFloat.pi / 2.0 + CGFloat(index) * CGFloat.pi / 5.0
            let point = CGPoint(x: center.x + cos(angle) * radius,
                                y: center.y + sin(angle) * radius)
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.close()
        return path
    }

    /// 圆形头像占位图（首字母）
    static func avatar(with text: String, size: CGFloat = 56, color: UIColor = Theme.primary) -> UIImage {
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        UIGraphicsBeginImageContextWithOptions(rect.size, false, 0)
        let circle = UIBezierPath(ovalIn: rect)
        color.withAlphaComponent(0.15).setFill()
        circle.fill()
        let attributes: AttributeDictionary = [
            TextAttribute.font: UIFont.boldSystemFont(ofSize: size * 0.42),
            TextAttribute.foregroundColor: color
        ]
        let textSize = TextPainter.size(of: text, attributes: attributes)
        let textRect = CGRect(x: (size - textSize.width) / 2.0,
                              y: (size - textSize.height) / 2.0,
                              width: textSize.width,
                              height: textSize.height)
        TextPainter.draw(text, in: textRect, attributes: attributes)
        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        return image
    }
}
