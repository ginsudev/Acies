//
//  PreviousTrackUseCase.swift
//  Acies
//

import AciesC

/// Goes to the previous track. `SBMediaController` can do this too, but iOS 27 renumbered its commands.
struct PreviousTrackUseCase {
    func callAsFunction() {
        MRMediaRemoteSendCommand(.previousTrack, nil)
    }
}
