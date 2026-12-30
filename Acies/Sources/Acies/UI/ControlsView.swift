//
//  ControlsView.swift
//  Acies
//

import UIKit

/// The previous, play and next buttons.
final class ControlsView: UIView {
    var onPlayPause: (() -> Void)?

    var isPlaying = false {
        didSet { updatePlayButton() }
    }

    private let previousButton = OutlinedButton()
    private let playButton = OutlinedButton()
    private let nextButton = OutlinedButton()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUp(previousButton, imageName: "previous", label: "Previous track", inset: 10)
        setUp(playButton, imageName: "play", label: "Play", inset: 5)
        setUp(nextButton, imageName: "next", label: "Next track", inset: 10)
        previousButton.onTap = { PreviousTrackUseCase()() }
        nextButton.onTap = { NextTrackUseCase()() }
        playButton.onTap = { [weak self] in self?.onPlayPause?() }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let large = bounds.height
        let small = large - 10
        // Bounds and centre, as setting a frame during the tap animation would distort the button.
        [previousButton, nextButton].forEach { $0.bounds.size = CGSize(width: small, height: small) }
        playButton.bounds.size = CGSize(width: large, height: large)
        previousButton.center = CGPoint(x: small / 2, y: bounds.midY)
        playButton.center = CGPoint(x: bounds.midX, y: bounds.midY)
        nextButton.center = CGPoint(x: bounds.maxX - small / 2, y: bounds.midY)
    }

    private func setUp(_ button: OutlinedButton, imageName: String, label: String, inset: CGFloat) {
        button.setImage(.acies(imageName)?.withRenderingMode(.alwaysTemplate), for: .normal)
        button.imageInset = inset
        button.accessibilityLabel = label
        button.bouncesOnTap = true
        addSubview(button)
    }

    private func updatePlayButton() {
        let image = UIImage.acies(isPlaying ? "pause" : "play")
        playButton.setImage(image?.withRenderingMode(.alwaysTemplate), for: .normal)
        playButton.accessibilityLabel = isPlaying ? "Pause" : "Play"
    }
}
