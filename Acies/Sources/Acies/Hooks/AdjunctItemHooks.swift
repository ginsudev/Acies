//
//  AdjunctItemHooks.swift
//  Acies
//

import AciesC
import CydiaSubstrate
import Shook
import UIKit

/// Replaces the media player on iOS 15, where SpringBoard draws it above the notifications.
@HookGroup
final class AdjunctItemHooks {

    @ClassHook("CSAdjunctListItem", type: CSAdjunctListItem.self)
    final class CSAdjunctListItem_Hook {

        /// iOS sizes, places and animates whichever view controller it finds here.
        @Hook("setContentHost:")
        func setContentHost(_ host: UIViewController?) {
            guard let host, target.identifier == "SBDashBoardNowPlayingAssertionIdentifier" else {
                orig.setContentHost(host)
                return
            }
            orig.setContentHost(PlayerViewController(replacing: host))
        }
    }
}
