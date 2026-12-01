//
//  Date+Acheron.swift
//  Acheron
//
//  Created by Joe Charlier on 4/7/19.
//  Copyright © 2019 Aepryus Software. All rights reserved.
//

import Foundation

public extension Date {

    init(_ string: String) {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yy"
        formatter.locale = NSLocale(localeIdentifier: "en_US_POSIX") as Locale
        let date = formatter.date(from: string)!
        self.init(timeInterval:0, since:date)
    }

    private static var formatters: [String:DateFormatter] = [:]
    func format(_ template: String) -> String {
        var formatter = Date.formatters[template]
        if formatter == nil {
            formatter = DateFormatter()
            formatter!.dateFormat = template
            Date.formatters[template] = formatter
        }
        return formatter!.string(from: self)
    }

    @available(iOS, obsoleted: 15.0)
    @available(macOS, obsoleted: 12.0)
    @available(macCatalyst, obsoleted: 15.0)
    @available(tvOS, obsoleted: 15.0)
    @available(watchOS, obsoleted: 8.0)
    static var now: Date { Date() }

    static var isoFormatter: DateFormatter = {
        var formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        return formatter
    }()
    static var iso8601Formatter: ISO8601DateFormatter = {
        let formatter: ISO8601DateFormatter = ISO8601DateFormatter()
        if #available(iOS 11, *) {
            formatter.formatOptions = [.withFractionalSeconds, .withInternetDateTime]
        }
        return formatter
    }()
    func toISOFormattedString() -> String { Date.isoFormatter.string(from: self) }
    static func fromISOFormatted(string: String) -> Date? { Date.fromStamp(string) ?? Date.iso8601Formatter.date(from: string) ?? Date.isoFormatter.date(from: string) }
    // What toISOFormattedString writes, read by hand: the formatters cost more than the rest of reading a
    // document put together. Before 1600 the formatter's calendar turns Julian, so those go to it.
    private static func fromStamp(_ string: String) -> Date? {
        let u: [UInt8] = Array(string.utf8)
        guard u.count == 24, u[4] == 45, u[7] == 45, u[10] == 84, u[13] == 58, u[16] == 58, u[19] == 43 || u[19] == 45 else { return nil }
        func number(_ from: Int, _ to: Int) -> Int? {
            var n: Int = 0
            for i in from..<to {
                guard u[i] >= 48, u[i] <= 57 else { return nil }
                n = n*10 + Int(u[i] - 48)
            }
            return n
        }
        guard let year = number(0, 4), let month = number(5, 7), let day = number(8, 10),
              let hour = number(11, 13), let minute = number(14, 16), let second = number(17, 19),
              let offsetHour = number(20, 22), let offsetMinute = number(22, 24),
              year >= 1600, 1...12 ~= month, 1...31 ~= day, hour < 24, minute < 60, second < 60
        else { return nil }
        let y: Int = month <= 2 ? year - 1 : year
        let era: Int = y / 400
        let yearOfEra: Int = y - era*400
        let dayOfYear: Int = (153*(month > 2 ? month - 3 : month + 9) + 2)/5 + day - 1
        let days: Int = era*146097 + yearOfEra*365 + yearOfEra/4 - yearOfEra/100 + dayOfYear - 719468
        let offset: Int = (offsetHour*3600 + offsetMinute*60) * (u[19] == 45 ? -1 : 1)
        return Date(timeIntervalSince1970: TimeInterval(days*86400 + hour*3600 + minute*60 + second - offset))
    }
}
