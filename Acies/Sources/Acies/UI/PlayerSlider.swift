//
//  PlayerSlider.swift
//  Acies
//

import UIKit

/// A capsule slider for the track's position and the volume.
final class PlayerSlider: UIView {
    /// Called while dragging, and once more with `isFinished` at the end.
    var onChange: ((_ value: Float, _ isFinished: Bool) -> Void)?

    var maximumValue: Float = 1 {
        didSet { setNeedsLayout() }
    }

    var isEnabled = true {
        didSet { drag.isEnabled = isEnabled }
    }

    var borderColour: UIColor = .white {
        didSet { updateBorder() }
    }

    private(set) var isDragging = false

    private var value: Float = 0
    private let trackView = UIView()
    private let thumbView = UIView()
    private let drag = UILongPressGestureRecognizer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        layer.borderWidth = 0.7
        backgroundColor = .white
        trackView.backgroundColor = .lightGray
        thumbView.backgroundColor = .white
        addSubview(trackView)
        addSubview(thumbView)

        // It starts at once, so the notification list doesn't scroll or swipe instead.
        drag.minimumPressDuration = 0
        drag.addTarget(self, action: #selector(didDrag))
        addGestureRecognizer(drag)

        isAccessibilityElement = true
        accessibilityTraits = .adjustable
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setValue(_ value: Float) {
        guard !isDragging else { return }
        self.value = value
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let radius = bounds.height / 2
        layer.cornerRadius = radius
        thumbView.layer.cornerRadius = radius
        let fraction = maximumValue > 0 ? CGFloat(min(max(value / maximumValue, 0), 1)) : 0
        let thumbX = fraction * (bounds.width - bounds.height)
        thumbView.frame = CGRect(x: thumbX, y: 0, width: bounds.height, height: bounds.height)
        trackView.frame = CGRect(x: thumbX + radius, y: 0, width: bounds.width - thumbX - radius, height: bounds.height)
    }

    /// It's only 15pt tall, so it takes touches just outside too.
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        isEnabled && bounds.insetBy(dx: -5, dy: -10).contains(point)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateBorder()
    }

    private func updateBorder() {
        layer.borderColor = borderColour.resolvedColor(with: traitCollection).cgColor
    }

    @objc private func didDrag(_ recogniser: UILongPressGestureRecognizer) {
        switch recogniser.state {
        case .began, .changed:
            isDragging = true
            let position = recogniser.location(in: self).x - bounds.height / 2
            let fraction = min(max(position / max(bounds.width - bounds.height, 1), 0), 1)
            value = Float(fraction) * maximumValue
            setNeedsLayout()
            onChange?(value, false)
        case .ended:
            isDragging = false
            onChange?(value, true)
        default:
            isDragging = false
        }
    }
}

// MARK: - Accessibility

extension PlayerSlider {
    override var accessibilityValue: String? {
        get { "\(Int((maximumValue > 0 ? value / maximumValue : 0) * 100))%" }
        set { }
    }

    override func accessibilityIncrement() {
        adjust(by: 0.1)
    }

    override func accessibilityDecrement() {
        adjust(by: -0.1)
    }

    private func adjust(by fraction: Float) {
        guard isEnabled else { return }
        setValue(min(max(value + fraction * maximumValue, 0), maximumValue))
        onChange?(value, true)
    }
}
