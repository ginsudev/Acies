//
//  AppInfoView.swift
//  Acies
//

import AciesC
import GSCore
import UIKit

/// The icon and name of the playing app. Tapping it opens the app.
final class AppInfoView: UIControl {
    var onTap: (() -> Void)?

    private let iconView = UIImageView()
    private let nameLabel = UILabel()
    private var identifier: String?

    override init(frame: CGRect) {
        super.init(frame: frame)
        iconView.contentMode = .scaleAspectFit
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.8

        let stack = UIStackView(arrangedSubviews: [iconView, nameLabel])
        stack.spacing = 10
        stack.isUserInteractionEnabled = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalTo: iconView.heightAnchor),
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
        addTarget(self, action: #selector(didTap), for: .touchUpInside)
        isAccessibilityElement = true
        accessibilityTraits = .button
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        nameLabel.textColor = tintColor
    }

    func show(_ application: SBApplication?) {
        nameLabel.text = application?.displayName
        accessibilityLabel = application?.displayName
        guard identifier == nil || identifier != application?.bundleIdentifier else { return }
        identifier = application?.bundleIdentifier
        iconView.image = identifier.flatMap(UIImage.icon) ?? UIImage(systemName: "questionmark.app.fill")
    }

    @objc private func didTap() {
        onTap?()
    }
}
