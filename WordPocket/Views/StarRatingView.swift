//
//  StarRatingView.swift
//  随身记单词
//
//  星级标识：用 UIImageView 组合展示单词难度（1~3 星），
//  满足「UIImageView 为不同难度单词配置星级标识」的要求。
//

import UIKit

final class StarRatingView: UIView {

    private var imageViews: [UIImageView] = []
    private let maxStars: Int

    /// 当前星级，赋值后立即刷新
    var starCount: Int = 1 {
        didSet {
            updateImages()
        }
    }

    init(maxStars: Int = 3, starSize: CGFloat = 14) {
        self.maxStars = maxStars
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        for _ in 0..<maxStars {
            let imageView = UIImageView()
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.contentMode = .scaleAspectFit
            imageView.widthAnchor.constraint(equalToConstant: starSize).isActive = true
            imageView.heightAnchor.constraint(equalToConstant: starSize).isActive = true
            imageViews.append(imageView)
        }
        let stack = UIStackView(arrangedSubviews: imageViews)
        stack.axis = .horizontal
        stack.spacing = 2
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
        updateImages()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateImages() {
        for (index, imageView) in imageViews.enumerated() {
            imageView.image = IconFactory.star(filled: index < starCount)
        }
    }
}
