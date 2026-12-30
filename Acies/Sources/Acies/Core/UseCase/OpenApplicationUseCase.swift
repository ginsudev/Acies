//
//  OpenApplicationUseCase.swift
//  Acies
//

import GSCore

/// Opens an app. If the device is locked, iOS asks for the passcode first.
struct OpenApplicationUseCase {
    func callAsFunction(_ identifier: String) {
        ApplicationService().open(app: .custom(identifier))
    }
}
