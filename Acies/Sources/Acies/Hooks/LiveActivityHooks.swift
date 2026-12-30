//
//  LiveActivityHooks.swift
//  Acies
//

import AciesC
import CydiaSubstrate
import Shook
import UIKit

/// Replaces the media player from iOS 16, where it's a Live Activity that the MediaRemoteUI app draws.
@HookGroup
final class LiveActivityHooks {
    private static let mediaPlayerIdentifier = "com.apple.MediaRemoteUI"

    @ClassHook("CSListItem", type: CSListItem.self)
    final class CSListItem_Hook {

        /// iOS sets this once, before it adds the item to the notification list.
        /// It sizes, places and animates whichever view controller it finds here.
        @Hook("setContentHost:")
        func setContentHost(_ host: UIViewController?) {
            guard let host, target.groupingIdentifier == mediaPlayerIdentifier else {
                orig.setContentHost(host)
                return
            }
            orig.setContentHost(PlayerViewController(replacing: host))
        }
    }

    @ClassHook("CSCoverSheetViewController", type: CSCoverSheetViewController.self)
    final class CSCoverSheetViewController_Hook {

        /// The full screen artwork is separate from the player, so it would stay behind ours.
        @Hook("_addBackgroundContentViewControllerForAction:")
        func addBackgroundContent(_ action: SBSLockScreenContentAction?) {
            guard action?.configurationObject?.clientBundleIdentifier != mediaPlayerIdentifier else { return }
            orig.addBackgroundContent(action)
        }
    }
}
