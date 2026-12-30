//
//  OutlinedButton.swift
//  Acies
//

import UIKit

/// A button with a thin, rounded outline in its tint colour.
class OutlinedButton: UIButton {
    var onTap: (() -> Void)?

    /// The space between the outline and the image.
    var imageInset: CGFloat = 5

    /// Whether the button shrinks for a moment when it's tapped.
    var bouncesOnTap = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.borderWidth = 0.7
        clipsToBounds = true
        imageView?.contentMode = .scaleAspectFit
        addTarget(self, action: #selector(didTap), for: .touchUpInside)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.height / 2
        imageView?.frame = bounds.insetBy(dx: imageInset, dy: imageInset)
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        updateBorder()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateBorder()
    }

    private func updateBorder() {
        layer.borderColor = tintColor.resolvedColor(with: traitCollection).cgColor
    }

    @objc private func didTap() {
        onTap?()
        guard bouncesOnTap else { return }
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        } completion: { _ in
            UIView.animate(withDuration: 0.1) { self.transform = .identity }
        }
    }
}
