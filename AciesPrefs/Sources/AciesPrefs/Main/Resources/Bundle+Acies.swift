//
//  Bundle+Acies.swift
//  AciesPrefs
//

import Foundation
import GSCore

extension Bundle {
    static var acies: Bundle {
        Bundle(path: "/Library/PreferenceBundles/AciesPrefs.bundle/".rootify)!
    }
}
