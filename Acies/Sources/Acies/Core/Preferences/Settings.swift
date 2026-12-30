//
//  Settings.swift
//  Acies
//

import Foundation

/// The keys match version 1's settings, so upgrading keeps them.
struct Settings {
    let isEnabled: Bool
    /// Whether the background is the artwork's colour. Otherwise, it's the blur that iOS draws.
    let showsBackground: Bool
    let showsTopBar: Bool

    init(withDictionary dict: [String: Any]) {
        isEnabled = dict.bool(forKey: "isEnabled") ?? true
        showsBackground = dict.bool(forKey: "showsBG") ?? true
        showsTopBar = dict.bool(forKey: "showsTopBar") ?? true
    }
}

private extension [String: Any] {
    /// Version 1 also accepted values saved as text.
    func bool(forKey key: String) -> Bool? {
        self[key] as? Bool ?? (self[key] as? NSString)?.boolValue
    }
}
