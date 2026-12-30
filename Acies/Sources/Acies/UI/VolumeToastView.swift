//
//  VolumeToastView.swift
//  Acies
//

import UIKit

/// A bubble with a volume slider that points at the volume button.
final class VolumeToastView: UIView {
    private static let arrowSize = CGSize(width: 20, height: 10)

    let slider = PlayerSlider()

    /// Where the arrow points, from the left edge.
    var arrowX: CGFloat = 0 {
        didSet { setNeedsLayout() }
    }

    private var shape: CAShapeLayer { layer as! CAShapeLayer }

    override class var layerClass: AnyClass { CAShapeLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        shape.fillColor = UIColor.gray.withAlphaComponent(0.9).cgColor
        slider.accessibilityLabel = "Volume"
        addSubview(slider)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let arrow = Self.arrowSize
        let content = bounds.inset(by: UIEdgeInsets(top: arrow.height, left: 0, bottom: 0, right: 0))
        let path = UIBezierPath(roundedRect: content, cornerRadius: 12)
        path.move(to: CGPoint(x: arrowX - arrow.width / 2, y: arrow.height))
        path.addLine(to: CGPoint(x: arrowX, y: 0))
        path.addLine(to: CGPoint(x: arrowX + arrow.width / 2, y: arrow.height))
        path.close()
        shape.path = path.cgPath
        slider.frame = CGRect(x: 10, y: content.midY - 7.5, width: bounds.width - 20, height: 15)
    }
}
