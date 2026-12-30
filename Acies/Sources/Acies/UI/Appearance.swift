//
//  Appearance.swift
//  Acies
//

import GSCore
import UIKit

extension UIImage {
    /// One of the images that comes with the tweak.
    static func acies(_ name: String) -> UIImage? {
        UIImage(contentsOfFile: "/Library/Application Support/Acies/\(name).png".rootify)
    }
}

extension UIColor {
    /// Whether white text is easier to read on this colour than black.
    var isDark: Bool {
        var (red, green, blue): (CGFloat, CGFloat, CGFloat) = (0, 0, 0)
        guard getRed(&red, green: &green, blue: &blue, alpha: nil) else { return true }
        return red * 0.299 + green * 0.587 + blue * 0.114 < 0.5
    }
}
