//
//  VolumeManager.swift
//  Acies
//

import AciesC
import Combine

/// Follows and changes the media volume.
final class VolumeManager: NSObject {
    @Published private(set) var volume: Float = 0

    private let controller = MPVolumeController()

    override init() {
        super.init()
        controller.delegate = self
        volume = controller.volumeValue
    }

    func setVolume(_ volume: Float) {
        controller.volumeValue = volume
    }
}

// MARK: - MPVolumeControllerDelegate

extension VolumeManager: MPVolumeControllerDelegate {
    func volumeController(_ controller: MPVolumeController, volumeValueDidChange value: Float) {
        DispatchQueue.main.async { [weak self] in self?.volume = value }
    }
}
