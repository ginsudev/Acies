//
//  AppInfoView.swift
//  Acies
//

import GSCore
import UIKit

/// The icon and name of the playing app. Tapping it opens the app.
final class AppInfoView: UIControl {
    var onTap: (() -> Void)?

    private let iconView = UIImageView()
    private let nameLabel = UILabel()
    /// The app whose icon is showing.
    private var iconIdentifier: String?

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
        // Not required, as the stack makes the icon 0pt wide while it's hidden.
        let iconWidth = iconView.widthAnchor.constraint(equalTo: iconView.heightAnchor)
        iconWidth.priority = .defaultHigh
        NSLayoutConstraint.activate([
            iconWidth,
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

    func show(_ application: PlayingApp?) {
        nameLabel.text = application?.name
        accessibilityLabel = application?.name
        guard iconIdentifier == nil || iconIdentifier != application?.identifier else { return }
        let icon = application.flatMap { UIImage.icon(bundleIdentifier: $0.identifier) }
        iconView.image = icon
        iconView.isHidden = icon == nil
        // Only kept if there's an icon, so a missing one is tried again.
        iconIdentifier = icon == nil ? nil : application?.identifier
    }

    @objc private func didTap() {
        onTap?()
    }
}
