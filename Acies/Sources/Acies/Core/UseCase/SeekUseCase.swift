//
//  SeekUseCase.swift
//  Acies
//

import AciesC
import Foundation

/// Moves the current media to a time, in seconds.
struct SeekUseCase {
    func callAsFunction(to position: TimeInterval) {
        MRMediaRemoteSetElapsedTime(position)
    }
}
