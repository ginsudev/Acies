//
//  PreferenceManager.swift
//  Acies
//

import Foundation
import GSCore

final class PreferenceManager {
    static let shared = PreferenceManager()

    private static let path = "/var/mobile/Library/Preferences/com.ginsu.acies.plist".rootify

    private(set) var settings = Settings(withDictionary: [:])

    private init() { }

    func loadSettings() {
        settings = .init(withDictionary: URL(fileURLWithPath: Self.path).plistDict())
    }
}
