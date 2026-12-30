//
//  PreferenceStorage.swift
//  AciesPrefs
//

import Comet
import Foundation
import GSCore

final class PreferenceStorage: ObservableObject {
    private static let registry: String = {
        let directory = "/var/mobile/Library/Preferences".rootify
        // Comet can't save if the directory is missing.
        try? FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        return directory + "/com.ginsu.acies.plist"
    }()

    // The keys match version 1's settings, so upgrading keeps them.
    @Published(key: "isEnabled", registry: registry) var isEnabled = true

    // Appearance
    @Published(key: "showsBG", registry: registry) var showsBackground = true
    @Published(key: "showsTopBar", registry: registry) var showsTopBar = true
}
