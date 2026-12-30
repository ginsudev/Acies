//
//  Acies.swift
//  Acies
//

import AciesC
import UIKit

// MARK: - Tweak

@objc(AciesTweak)
@objcMembers
public final class AciesTweak: NSObject {

    public static func setup() {
        PreferenceManager.shared.loadSettings()
        guard PreferenceManager.shared.settings.isEnabled else { return }

        if #available(iOS 16.0, *) {
            LiveActivityHooks.activate()
        }
        // Only iOS 15 is known to use this. Later versions still have the class, so it's harmless there.
        AdjunctItemHooks.activate()
    }
}
