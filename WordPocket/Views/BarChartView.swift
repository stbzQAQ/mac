//
//  BarChartView.swift
//  随身记单词
//
//  近 7 天学习趋势柱状图：纯 Core Graphics 绘制，不依赖第三方图表库。
//  支持空数据占位、数值标注、今日高亮。
//

import UIKit

final class BarChartView: UIView {

    /// (日期标签, 学习数量)
    var data: [(label: String, value: Int)] = [] {
        didSet {
            setNeedsDisplay()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
    }

    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        backgroundColor = .clear
        isOpaque = false
    }

    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }

        let inset: CGFloat = 12
        let chartRect = CGRect(x: inset,
                               y: inset + 14,
                               width: rect.width - inset * 2,
                               height: rect.height - inset * 2 - 44)

        // 1. 空数据
        guard !data.isEmpty, chartRect.height > 0 else {
            drawCenteredText("暂无学习数据", in: rect)
            return
        }

        // 2. 网格线
        context.setStrokeColor(Theme.separator.cgColor)
        context.setLineWidth(0.5)
        let gridLines = 4
        for index in 0...gridLines {
            let y = chartRect.maxY - chartRect.height * CGFloat(index) / CGFloat(gridLines)
            context.move(to: CGPoint(x: chartRect.minX, y: y))
            context.addLine(to: CGPoint(x: chartRect.maxX, y: y))
        }
        context.strokePath()

        // 3. 计算柱宽
        let maxValue = max(data.map { $0.value }.max() ?? 0, 1)
        let count = CGFloat(data.count)
        let slotWidth = chartRect.width / count
        let barWidth = min(slotWidth * 0.46, 26)

        // 4. 逐柱绘制
        for (index, item) in data.enumerated() {
            let centerX = chartRect.minX + slotWidth * (CGFloat(index) + 0.5)
            let rawHeight = chartRect.height * CGFloat(item.value) / CGFloat(maxValue)
            let barHeight = item.value > 0 ? max(rawHeight, 3) : 0
            let barRect = CGRect(x: centerX - barWidth / 2,
                                 y: chartRect.maxY - barHeight,
                                 width: barWidth,
                                 height: barHeight)

            let isToday = index == data.count - 1
            let color = isToday ? Theme.primary : Theme.primary.withAlphaComponent(0.45)
            let path = UIBezierPath(roundedRect: barRect, cornerRadius: barWidth / 2)
            color.setFill()
            path.fill()

            // 数值
            if item.value > 0 {
                let valueText = "\(item.value)"
                let attributes: AttributeDictionary = [
                    TextAttribute.font: UIFont.boldSystemFont(ofSize: 10),
                    TextAttribute.foregroundColor: isToday ? Theme.primaryDark : Theme.textSecondary
                ]
                let size = TextPainter.size(of: valueText, attributes: attributes)
                TextPainter.draw(valueText,
                                 at: CGPoint(x: centerX - size.width / 2, y: barRect.minY - size.height - 3),
                                 attributes: attributes)
            }

            // 日期标签（只显示 日）
            let label = item.label
            let display = label.components(separatedBy: "-").last ?? label
            let labelAttributes: AttributeDictionary = [
                TextAttribute.font: UIFont.systemFont(ofSize: 10),
                TextAttribute.foregroundColor: isToday ? Theme.primary : Theme.textSecondary
            ]
            let labelSize = TextPainter.size(of: display, attributes: labelAttributes)
            TextPainter.draw(display,
                             at: CGPoint(x: centerX - labelSize.width / 2, y: chartRect.maxY + 8),
                             attributes: labelAttributes)
        }
    }

    private func drawCenteredText(_ text: String, in rect: CGRect) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let attributes: AttributeDictionary = [
            TextAttribute.font: Theme.bodyFont(14),
            TextAttribute.foregroundColor: Theme.textSecondary,
            TextAttribute.paragraphStyle: paragraph
        ]
        TextPainter.draw(text, in: rect.insetBy(dx: 10, dy: rect.height / 2 - 10), attributes: attributes)
    }
}
