//
//  PlayingApp.swift
//  Acies
//

import AciesC

/// The app that's playing, or was last.
struct PlayingApp {
    let identifier: String
    let name: String?

    init?(client: MRClient?) {
        // Safari and others play through a helper process, which names the app as its parent.
        let identifiers = [client?.parentApplicationBundleIdentifier, client?.bundleIdentifier]
        guard let identifier = identifiers.compactMap({ $0 }).first(where: { !$0.isEmpty }) else { return nil }
        self.identifier = identifier
        name = SBApplicationController.sharedInstance()?.application(withBundleIdentifier: identifier)?.displayName
            ?? client?.displayName
    }
}
