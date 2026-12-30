//
//  Track.swift
//  Acies
//

import AciesC
import Foundation

/// What's playing, and where it was up to when iOS last said.
struct Track: Equatable {
    var title = ""
    var artist = ""
    var artworkData: Data?
    var duration: TimeInterval = 0
    private var elapsed: TimeInterval = 0
    private var rate = 0.0
    private var timestamp = Date()

    init() { }

    init(info: [AnyHashable: Any]) {
        title = info[kMRMediaRemoteNowPlayingInfoTitle] as? String ?? ""
        artist = info[kMRMediaRemoteNowPlayingInfoArtist] as? String ?? ""
        artworkData = info[kMRMediaRemoteNowPlayingInfoArtworkData] as? Data
        duration = info[kMRMediaRemoteNowPlayingInfoDuration] as? TimeInterval ?? 0
        elapsed = info[kMRMediaRemoteNowPlayingInfoElapsedTime] as? TimeInterval ?? 0
        rate = info[kMRMediaRemoteNowPlayingInfoPlaybackRate] as? Double ?? 0
        timestamp = info[kMRMediaRemoteNowPlayingInfoTimestamp] as? Date ?? Date()
    }

    /// Where the track is up to now.
    var position: TimeInterval {
        let position = max(0, elapsed + Date().timeIntervalSince(timestamp) * rate)
        return duration > 0 ? min(position, duration) : position
    }

    /// Shows a seek straight away, before the app reports it.
    mutating func seek(to position: TimeInterval) {
        elapsed = position
        timestamp = Date()
    }
}
