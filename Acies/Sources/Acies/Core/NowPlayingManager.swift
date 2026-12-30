//
//  NowPlayingManager.swift
//  Acies
//

import AciesC
import Combine
import Foundation

/// Follows what's playing while the player is on screen.
final class NowPlayingManager {
    @Published private(set) var track = Track()
    @Published private(set) var isPlaying = false
    @Published private(set) var application: PlayingApp?

    private var changes: AnyCancellable?

    func start() {
        guard changes == nil else { return }
        changes = Publishers.MergeMany([
            Notification.Name.mrMediaRemoteNowPlayingInfoDidChange,
            Notification.Name.mrMediaRemoteNowPlayingApplicationDidChange,
            Notification.Name.mrMediaRemoteNowPlayingApplicationIsPlayingDidChange
        ].map { NotificationCenter.default.publisher(for: $0) })
            // Several arrive at once when the track changes.
            .debounce(for: .milliseconds(50), scheduler: DispatchQueue.main)
            .sink { [weak self] _ in self?.refresh() }
        refresh()
    }

    func stop() {
        changes = nil
    }

    func seek(to position: TimeInterval) {
        let position = track.duration > 0 ? min(max(0, position), track.duration) : max(0, position)
        track.seek(to: position)
        SeekUseCase()(to: position)
    }

    func togglePlayPause() {
        // Shown straight away, as the app can take a moment to answer.
        isPlaying.toggle()
        TogglePlayPauseUseCase()()
    }

    private func refresh() {
        // Not from `SBMediaController`, which only knows about apps that are running.
        MRMediaRemoteGetNowPlayingClient(.main) { [weak self] client in
            guard let application = PlayingApp(client: client) else { return }
            self?.application = application
        }
        MRMediaRemoteGetNowPlayingInfo(.main) { [weak self] info in
            guard let info, !info.isEmpty else { return }
            self?.track = Track(info: info)
        }
        MRMediaRemoteGetNowPlayingApplicationIsPlaying(.main) { [weak self] isPlaying in
            self?.isPlaying = isPlaying
        }
    }
}
