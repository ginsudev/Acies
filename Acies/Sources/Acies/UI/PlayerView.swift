//
//  PlayerView.swift
//  Acies
//

import GSCore
import UIKit

protocol PlayerViewDelegate: AnyObject {
    func playerViewDidTapPlayPause()
    func playerViewDidSeek(to position: TimeInterval)
    func playerViewDidSkip(by interval: TimeInterval)
    func playerViewDidTapApplication()
    func playerViewDidTapVolume()
    func playerViewDidChangeVolume(to volume: Float)
    func playerViewDidTapListeningMode()
}

final class PlayerView: UIView {
    static let height: CGFloat = 350

    private enum Metrics {
        static let topBarHeight: CGFloat = 55
        static let artworkSize: CGFloat = 128
        static let artworkTop: CGFloat = 10
        static let controlsHeight: CGFloat = 50
        static let spacing: CGFloat = 20
        static let labelsHeight: CGFloat = 30
        static let sliderHeight: CGFloat = 15
        static let timeWidth: CGFloat = 40
        static let margin: CGFloat = 10
        static let skipInterval: TimeInterval = 10
    }

    weak var delegate: PlayerViewDelegate?

    /// Nil when it's turned off in settings.
    let topBar: TopBarView?
    let controls = ControlsView()
    private(set) var volumeToast: VolumeToastView?

    var isProgressHidden = false {
        didSet { progressViews.forEach { $0.alpha = isProgressHidden ? 0 : 1 } }
    }

    private let showsBackground: Bool
    private let artworkView = UIImageView()
    private let titleLabel = UILabel()
    private let artistLabel = UILabel()
    private let slider = PlayerSlider()
    private let elapsedLabel = UILabel()
    private let durationLabel = UILabel()
    private var progressViews: [UIView] { [slider, elapsedLabel, durationLabel] }
    private var artworkRequest = 0

    init(settings: Settings) {
        topBar = settings.showsTopBar ? TopBarView() : nil
        showsBackground = settings.showsBackground
        super.init(frame: .zero)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    /// iOS asks for this. `UIView`'s own answer is its current size, which makes the player grow forever.
    override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: Self.height)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.width > 0 else { return }
        topBar?.frame = CGRect(x: 0, y: 0, width: bounds.width, height: Metrics.topBarHeight)

        let controlsWidth = bounds.width / 2
        controls.frame = CGRect(
            x: bounds.midX - controlsWidth / 2,
            y: bounds.height - Metrics.spacing - Metrics.controlsHeight,
            width: controlsWidth,
            height: Metrics.controlsHeight
        )
        artworkView.frame = CGRect(
            x: bounds.midX - Metrics.artworkSize / 2,
            y: Metrics.topBarHeight + Metrics.artworkTop,
            width: Metrics.artworkSize,
            height: Metrics.artworkSize
        )
        slider.frame = controls.frame.insetBy(dx: Metrics.sliderHeight, dy: 0)
        slider.frame.size.height = Metrics.sliderHeight
        slider.frame.origin.y = controls.frame.minY - Metrics.spacing - Metrics.sliderHeight

        let time = CGSize(width: Metrics.timeWidth, height: Metrics.sliderHeight)
        elapsedLabel.frame = CGRect(
            origin: CGPoint(x: slider.frame.minX - Metrics.margin - time.width, y: slider.frame.minY),
            size: time
        )
        durationLabel.frame = CGRect(
            origin: CGPoint(x: slider.frame.maxX + Metrics.margin, y: slider.frame.minY),
            size: time
        )

        let labels = CGRect(
            x: Metrics.margin,
            y: (artworkView.frame.maxY + slider.frame.minY - Metrics.labelsHeight) / 2,
            width: bounds.width - Metrics.margin * 2,
            height: Metrics.labelsHeight
        ).divided(atDistance: Metrics.labelsHeight / 2, from: .minYEdge)
        titleLabel.frame = labels.slice
        artistLabel.frame = labels.remainder
        layoutVolumeToast()
    }
}

// MARK: - Showing what's playing

extension PlayerView {
    func show(_ track: Track) {
        titleLabel.text = track.title
        artistLabel.text = track.artist
        // Live streams don't have a length.
        let hasDuration = track.duration > 0
        slider.isEnabled = hasDuration
        slider.maximumValue = hasDuration ? Float(track.duration) : 1
        durationLabel.text = hasDuration ? Self.format(track.duration) : nil
        showPosition(of: track)
    }

    func showPosition(of track: Track) {
        guard !slider.isDragging else { return }
        slider.setValue(track.duration > 0 ? Float(track.position) : 0)
        elapsedLabel.text = Self.format(track.position)
    }

    func showArtwork(_ data: Data?) {
        artworkRequest += 1
        let request = artworkRequest
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let artwork = data.flatMap(UIImage.init(data:)) ?? .acies("placeholder")
            let colour = artwork?.dominantColour()
            DispatchQueue.main.async {
                guard let self, self.artworkRequest == request else { return }
                self.artworkView.image = artwork
                if self.showsBackground, let colour {
                    self.setBackground(colour)
                }
            }
        }
    }

    func toggleVolumeToast(volume: Float) {
        if let toast = volumeToast {
            volumeToast = nil
            UIView.animate(withDuration: 0.2, animations: { toast.alpha = 0 }, completion: { _ in toast.removeFromSuperview() })
            return
        }
        let toast = VolumeToastView()
        toast.slider.setValue(volume)
        toast.slider.onChange = { [weak self] value, _ in self?.delegate?.playerViewDidChangeVolume(to: value) }
        toast.alpha = 0
        addSubview(toast)
        volumeToast = toast
        layoutVolumeToast()
        UIView.animate(withDuration: 0.2) { toast.alpha = 1 }
    }
}

// MARK: - Private

private extension PlayerView {
    static func format(_ interval: TimeInterval) -> String {
        let seconds = Int(interval)
        let time = String(format: "%02d:%02d", seconds / 60 % 60, seconds % 60)
        return seconds < 3600 ? time : String(format: "%02d:", seconds / 3600) + time
    }

    func setup() {
        artworkView.layer.cornerRadius = 7
        artworkView.layer.cornerCurve = .continuous
        artworkView.clipsToBounds = true
        artworkView.contentMode = .scaleAspectFill

        [titleLabel, artistLabel].forEach {
            $0.font = .systemFont(ofSize: 12)
            $0.textAlignment = .center
        }
        [elapsedLabel, durationLabel].forEach {
            $0.font = .monospacedDigitSystemFont(ofSize: 10, weight: .regular)
            $0.adjustsFontSizeToFitWidth = true
        }
        elapsedLabel.textAlignment = .right
        slider.accessibilityLabel = "Track position"

        [topBar, artworkView, titleLabel, artistLabel, slider, elapsedLabel, durationLabel, controls]
            .compactMap { $0 }
            .forEach(addSubview)
        setForeground(.label)

        controls.onPlayPause = { [weak self] in self?.delegate?.playerViewDidTapPlayPause() }
        topBar?.appInfo.onTap = { [weak self] in self?.delegate?.playerViewDidTapApplication() }
        topBar?.onTapVolume = { [weak self] in self?.delegate?.playerViewDidTapVolume() }
        topBar?.onTapListeningMode = { [weak self] in self?.delegate?.playerViewDidTapListeningMode() }
        slider.onChange = { [weak self] value, isFinished in
            self?.elapsedLabel.text = Self.format(TimeInterval(value))
            if isFinished { self?.delegate?.playerViewDidSeek(to: TimeInterval(value)) }
        }

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(didDoubleTap))
        doubleTap.numberOfTapsRequired = 2
        doubleTap.delegate = self
        addGestureRecognizer(doubleTap)
    }

    func setBackground(_ colour: UIColor) {
        UIView.animate(withDuration: 0.3) {
            self.backgroundColor = colour
            self.setForeground(colour.isDark ? .white : .black)
        }
    }

    func setForeground(_ colour: UIColor) {
        [titleLabel, artistLabel, elapsedLabel, durationLabel].forEach { $0.textColor = colour }
        slider.borderColour = colour
        controls.tintColor = colour
        topBar?.tintColor = colour
    }

    func layoutVolumeToast() {
        guard let toast = volumeToast, let topBar else { return }
        let buttons = topBar.convert(topBar.buttons.frame, to: self)
        let volumeButton = topBar.volumeButton.convert(topBar.volumeButton.bounds, to: self)
        toast.frame = CGRect(x: buttons.minX - 10, y: buttons.maxY, width: buttons.width + 10, height: 60)
        toast.arrowX = volumeButton.midX - toast.frame.minX
    }

    /// Skips back or forward when either side of the artwork is tapped twice.
    @objc func didDoubleTap(_ recogniser: UITapGestureRecognizer) {
        let x = recogniser.location(in: self).x
        let isForward = x > artworkView.frame.maxX
        guard isForward || x < artworkView.frame.minX else { return }
        delegate?.playerViewDidSkip(by: isForward ? Metrics.skipInterval : -Metrics.skipInterval)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        SkipEffectView.play(in: self, isForward: isForward)
    }
}

// MARK: - UIGestureRecognizerDelegate

extension PlayerView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        // Tapping a button or slider quickly isn't a skip.
        guard let view = touch.view else { return true }
        return !(view is UIControl) && !(view is PlayerSlider)
    }
}
