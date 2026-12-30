//
//  SkipEffectView.swift
//  Acies
//

import UIKit

/// The ripple and arrow shown on one side of the player after skipping.
final class SkipEffectView: UIView {
    static func play(in view: UIView, isForward: Bool) {
        let effect = SkipEffectView(frame: view.bounds)
        effect.isUserInteractionEnabled = false
        effect.clipsToBounds = true
        view.addSubview(effect)

        let size = view.bounds.height
        let ripple = UIView(frame: CGRect(x: 0, y: 0, width: size / 2, height: size))
        ripple.center = CGPoint(x: isForward ? view.bounds.maxX : 0, y: view.bounds.midY)
        ripple.backgroundColor = UIColor.gray.withAlphaComponent(0.5)
        ripple.layer.cornerRadius = size / 4
        ripple.transform = CGAffineTransform(scaleX: 0.01, y: 0.01)

        let arrow = UIImageView(image: UIImage(systemName: isForward ? "forward.fill" : "backward.fill"))
        arrow.frame = CGRect(x: isForward ? view.bounds.maxX - 35 : 15, y: view.bounds.midY - 10, width: 20, height: 20)
        arrow.contentMode = .scaleAspectFit
        arrow.tintColor = .white
        arrow.alpha = 0
        effect.addSubview(ripple)
        effect.addSubview(arrow)

        UIView.animate(withDuration: 0.3) {
            ripple.transform = .identity
            arrow.alpha = 1
        } completion: { _ in
            UIView.animate(withDuration: 0.3, animations: { effect.alpha = 0 }, completion: { _ in effect.removeFromSuperview() })
        }
    }
}
