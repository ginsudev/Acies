//
//  TopBarView.swift
//  Acies
//

import AciesC
import UIKit

/// The playing app, and buttons for the volume, audio route and listening mode.
final class TopBarView: UIView {
    let appInfo = AppInfoView()
    let volumeButton = OutlinedButton()
    let buttons = UIStackView()

    var onTapVolume: (() -> Void)?
    var onTapListeningMode: (() -> Void)?

    private let routeButton = RouteButton()
    private let listeningModeButton = OutlinedButton()

    override init(frame: CGRect) {
        super.init(frame: frame)
        volumeButton.setImage(UIImage(systemName: "speaker.wave.1.fill"), for: .normal)
        volumeButton.accessibilityLabel = "Volume"
        volumeButton.onTap = { [weak self] in self?.onTapVolume?() }
        listeningModeButton.setImage(UIImage(systemName: "ear.fill"), for: .normal)
        listeningModeButton.accessibilityLabel = "Listening mode"
        listeningModeButton.isHidden = true
        listeningModeButton.onTap = { [weak self] in self?.onTapListeningMode?() }

        buttons.spacing = 10
        buttons.translatesAutoresizingMaskIntoConstraints = false
        appInfo.translatesAutoresizingMaskIntoConstraints = false
        [listeningModeButton, volumeButton, routeButton].forEach(buttons.addArrangedSubview)
        addSubview(appInfo)
        addSubview(buttons)

        NSLayoutConstraint.activate([
            volumeButton.widthAnchor.constraint(equalToConstant: 35),
            listeningModeButton.widthAnchor.constraint(equalToConstant: 35),
            routeButton.widthAnchor.constraint(equalToConstant: 100),
            buttons.heightAnchor.constraint(equalToConstant: 35),
            buttons.topAnchor.constraint(equalTo: topAnchor, constant: 10),
            buttons.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -10),
            appInfo.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            appInfo.centerYAnchor.constraint(equalTo: buttons.centerYAnchor),
            appInfo.heightAnchor.constraint(equalToConstant: 30),
            appInfo.trailingAnchor.constraint(lessThanOrEqualTo: buttons.leadingAnchor, constant: -10)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func show(_ route: MPAVRoute?) {
        routeButton.show(route)
        listeningModeButton.isHidden = ListeningDeviceResolver.resolve(route) == nil
    }
}
