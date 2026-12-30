//
//  PlayerViewController.swift
//  Acies
//

import AciesC
import Combine
import UIKit

/// Takes the place of Apple's media player on the lock screen. iOS decides where it goes and when it's shown.
final class PlayerViewController: UIViewController {
    /// iOS still expects Apple's player to exist, so it's kept but never shown.
    private let replacedHost: UIViewController
    private lazy var nowPlaying = NowPlayingManager()
    private lazy var routes = RouteManager()
    private lazy var volume = VolumeManager()

    private var playerView: PlayerView { view as! PlayerView }
    private var bag: Set<AnyCancellable> = []
    private var progressTimer: Timer?
    private var displayObserver: DisplayObserver?
    private var isAppeared = false
    private var isScreenOn = true

    init(replacing host: UIViewController) {
        replacedHost = host
        super.init(nibName: nil, bundle: nil)
        preferredContentSize = CGSize(width: 0, height: PlayerView.height)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        view = PlayerView(settings: PreferenceManager.shared.settings)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        playerView.delegate = self
        subscribe()

        // From iOS 16, iOS calls `setScreenOn` instead.
        if #unavailable(iOS 16.0) {
            displayObserver = DisplayObserver { [weak self] in self?.setScreenOn($0) }
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        isAppeared = true
        updateActivity()
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        isAppeared = false
        updateActivity()
    }

    override func _canShowWhileLocked() -> Bool {
        true
    }
}

// MARK: - Called by iOS

extension PlayerViewController {
    /// From iOS 16. It's also off while the Always-On display is showing.
    @objc(setScreenOn:)
    func setScreenOn(_ isScreenOn: Bool) {
        self.isScreenOn = isScreenOn
        updateActivity()
    }

    /// iOS 15 only. It uses the preferred width as well as the height, and leaves the view's own size to us.
    @objc(setContainerSize:)
    func setContainerSize(_ size: CGSize) {
        preferredContentSize = CGSize(width: size.width, height: PlayerView.height)
        view.frame = CGRect(origin: .zero, size: preferredContentSize)
    }

    /// iOS 15 only. Later versions clip the player themselves.
    @objc(setContainerCornerRadius:)
    func setContainerCornerRadius(_ radius: CGFloat) {
        view.layer.cornerRadius = radius
        view.layer.cornerCurve = .continuous
        view.clipsToBounds = true
    }

    @objc(containerCornerRadius)
    func containerCornerRadius() -> CGFloat {
        view.layer.cornerRadius
    }
}

// MARK: - Updates

private extension PlayerViewController {
    func subscribe() {
        nowPlaying.$track
            .sink { [weak self] in self?.playerView.show($0) }
            .store(in: &bag)

        nowPlaying.$track
            .map(\.artworkData)
            .removeDuplicates()
            .sink { [weak self] in self?.playerView.showArtwork($0) }
            .store(in: &bag)

        nowPlaying.$isPlaying
            .removeDuplicates()
            .sink { [weak self] in
                self?.playerView.controls.isPlaying = $0
                self?.updateProgressTimer(isPlaying: $0)
            }
            .store(in: &bag)

        nowPlaying.$application
            .sink { [weak self] in self?.playerView.topBar?.appInfo.show($0) }
            .store(in: &bag)

        guard let topBar = playerView.topBar else { return }
        routes.$route
            .sink { [weak topBar] in topBar?.show($0) }
            .store(in: &bag)

        volume.$volume
            .sink { [weak self] in self?.playerView.volumeToast?.slider.setValue($0) }
            .store(in: &bag)
    }

    /// Only follows what's playing while someone can see it.
    func updateActivity() {
        guard isViewLoaded else { return }
        let isActive = isAppeared && isScreenOn
        playerView.isProgressHidden = !isScreenOn
        if isActive {
            nowPlaying.start()
            if playerView.topBar != nil { routes.refresh() }
        } else {
            nowPlaying.stop()
        }
        updateProgressTimer(isPlaying: nowPlaying.isPlaying)
    }

    func updateProgressTimer(isPlaying: Bool) {
        let shouldRun = isAppeared && isScreenOn && isPlaying
        guard shouldRun != (progressTimer != nil) else { return }
        progressTimer?.invalidate()
        progressTimer = shouldRun
            ? .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                guard let self else { return }
                playerView.showPosition(of: nowPlaying.track)
            }
            : nil
    }
}

// MARK: - PlayerViewDelegate

extension PlayerViewController: PlayerViewDelegate {
    func playerViewDidTapPlayPause() {
        nowPlaying.togglePlayPause()
    }

    func playerViewDidSeek(to position: TimeInterval) {
        nowPlaying.seek(to: position)
    }

    func playerViewDidSkip(by interval: TimeInterval) {
        nowPlaying.seek(to: nowPlaying.track.position + interval)
    }

    func playerViewDidTapApplication() {
        guard let identifier = nowPlaying.application?.bundleIdentifier else { return }
        OpenApplicationUseCase()(identifier)
    }

    func playerViewDidTapVolume() {
        playerView.toggleVolumeToast(volume: volume.volume)
    }

    func playerViewDidChangeVolume(to volume: Float) {
        self.volume.setVolume(volume)
    }

    func playerViewDidTapListeningMode() {
        guard let device = ListeningDeviceResolver.resolve(routes.route) else { return }
        ChangeListeningModeUseCase()(on: device)
    }
}
