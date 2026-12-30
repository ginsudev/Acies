//
//  ListeningDeviceResolver.swift
//  Acies
//

import AciesC

/// The headphones behind a route, if they have listening modes to switch between.
enum ListeningDeviceResolver {
    static func resolve(_ route: MPAVRoute?) -> MRAVOutputDevice? {
        guard let device = (route as? MPAVOutputDeviceRoute)?.logicalLeaderOutputDevice,
              // Every device has the normal mode, even the speaker.
              let modes = device.availableBluetoothListeningModes, modes.count > 1
        else { return nil }
        return device
    }
}
