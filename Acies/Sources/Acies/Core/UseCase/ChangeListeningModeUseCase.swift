//
//  ChangeListeningModeUseCase.swift
//  Acies
//

import AciesC

/// Switches headphones to their next listening mode, such as noise cancellation or transparency.
struct ChangeListeningModeUseCase {
    func callAsFunction(on device: MRAVOutputDevice) {
        guard let device = device as? MRAVConcreteOutputDevice,
              let modes = device.availableBluetoothListeningModes, !modes.isEmpty
        else { return }
        let current = device.currentBluetoothListeningMode.flatMap(modes.firstIndex) ?? -1
        try? device.setCurrentBluetoothListeningMode(modes[(current + 1) % modes.count])
    }
}
