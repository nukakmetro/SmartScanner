//
//  Color+Ext.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import SwiftUI

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        _ = scanner.scanString("#")
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

extension Color {
    init(rgba hex: String) {
        let scanner = Scanner(string: hex)
        _ = scanner.scanString("#")

        var value: UInt64 = 0
        guard scanner.scanHexInt64(&value) else {
            self = .clear
            return
        }

        switch hex.count {
        case 9: // #RRGGBBAA
            let r = Double((value >> 24) & 0xFF) / 255
            let g = Double((value >> 16) & 0xFF) / 255
            let b = Double((value >> 8) & 0xFF) / 255
            let a = Double(value & 0xFF) / 255
            self.init(red: r, green: g, blue: b, opacity: a)
        case 7: // #RRGGBB
            let r = Double((value >> 16) & 0xFF) / 255
            let g = Double((value >> 8) & 0xFF) / 255
            let b = Double(value & 0xFF) / 255
            self.init(red: r, green: g, blue: b)
        default:
            self = .clear
        }
    }
}
