//
//  Date+Ext.swift
//  SmartScanner
//
//  Created by Айдар Тукаев on 10/24/25.
//

import Foundation

extension Date {
    /// Преобразует дату в строку по указанному формату
    func string(format: String, timeZone: TimeZone = .current, locale: Locale = Locale(identifier: "en_US_POSIX")) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.dateFormat = format
        return formatter.string(from: self)
    }
}
