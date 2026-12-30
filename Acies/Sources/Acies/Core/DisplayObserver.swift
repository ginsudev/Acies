//
//  DisplayObserver.swift
//  Acies
//

import Foundation
import notify

/// Says when the display turns on or off. Only iOS 15 needs it.
final class DisplayObserver {
    private var token = NOTIFY_TOKEN_INVALID

    init(onChange: @escaping (_ isOn: Bool) -> Void) {
        notify_register_dispatch("com.apple.iokit.hid.displayStatus", &token, .main) { token in
            var state: UInt64 = 1
            notify_get_state(token, &state)
            onChange(state != 0)
        }
    }

    deinit {
        notify_cancel(token)
    }
}
