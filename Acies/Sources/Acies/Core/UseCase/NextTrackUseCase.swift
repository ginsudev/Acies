//
//  NextTrackUseCase.swift
//  Acies
//

import AciesC

/// Goes to the next track. `SBMediaController` can do this too, but iOS 27 renumbered its commands.
struct NextTrackUseCase {
    func callAsFunction() {
        MRMediaRemoteSendCommand(.nextTrack, nil)
    }
}
