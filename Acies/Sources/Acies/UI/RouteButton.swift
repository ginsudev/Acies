//
//  RouteButton.swift
//  Acies
//

import AciesC
import UIKit

/// Shows where the audio is playing. Tapping it shows the other speakers and headphones.
final class RouteButton: OutlinedButton {
    private let iconView = UIImageView()
    private let nameLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        iconView.contentMode = .scaleAspectFit
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.8

        let stack = UIStackView(arrangedSubviews: [iconView, nameLabel])
        stack.spacing = 5
        stack.alignment = .center
        stack.isUserInteractionEnabled = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        NSLayoutConstraint.activate([
            iconView.widthAnchor.constraint(equalToConstant: 25),
            iconView.heightAnchor.constraint(equalToConstant: 25),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 5),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        onTap = { ShowRoutePickerUseCase()() }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func tintColorDidChange() {
        super.tintColorDidChange()
        nameLabel.textColor = tintColor
    }

    func show(_ route: MPAVRoute?) {
        // There's no route until something has played.
        let name = route?.routeName ?? UIDevice.current.localizedModel
        nameLabel.text = name
        accessibilityLabel = name
        iconView.image = UIImage(systemName: route?.symbolName ?? "iphone")
    }
}

private extension MPAVRoute {
    var symbolName: String {
        if isDeviceSpeakerRoute { return "iphone" }
        if isAirpodsRoute { return "airpods" }
        // Before HomePod, as a pair is one too.
        if isStereoPair { return "homepod.2.fill" }
        if isHomePodRoute { return "homepod.fill" }
        if isCarplayRoute { return "car.fill" }
        if isAppleTVRoute { return "appletv.fill" }
        if isHeadphonesRoute { return "headphones" }
        return "airplayaudio"
    }
}
