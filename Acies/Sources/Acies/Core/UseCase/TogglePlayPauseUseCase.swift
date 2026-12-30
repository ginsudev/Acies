//
//  TogglePlayPauseUseCase.swift
//  Acies
//

import AciesC

/// Plays or pauses the current media.
struct TogglePlayPauseUseCase {
    func callAsFunction() {
        MRMediaRemoteSendCommand(.togglePlayPause, nil)
    }
}
