//
//  DateAcheronTests.swift
//  AcheronTests
//

@testable import Acheron
import XCTest

final class DateAcheronTests: XCTestCase {
    /// Every stamp reads back as the formatter reads it, in any time zone, either side of a leap day.
    func test_stampsReadAsTheFormatterReadsThem() {
        var generator = SystemRandomNumberGenerator()
        let zones: [TimeZone] = ["America/Chicago", "Asia/Kolkata", "Pacific/Chatham", "UTC", "America/St_Johns", "Asia/Tokyo"].compactMap { TimeZone(identifier: $0) }
        for zone in zones {
            let formatter: DateFormatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
            formatter.timeZone = zone
            for _ in 0..<5_000 {
                let date: Date = Date(timeIntervalSince1970: TimeInterval(Int.random(in: -11_000_000_000...10_000_000_000, using: &generator)))
                let stamp: String = formatter.string(from: date)
                XCTAssertEqual(Date.fromISOFormatted(string: stamp), formatter.date(from: stamp), stamp)
            }
        }
        for stamp in ["2024-02-29T23:59:59-0600", "2000-03-01T00:00:00+0000", "1900-02-28T12:00:00+0530", "1600-01-01T00:00:00+0000"] {
            XCTAssertEqual(Date.fromISOFormatted(string: stamp), Date.isoFormatter.date(from: stamp), stamp)
        }
    }
    func test_otherStringsFallThrough() {
        XCTAssertNotNil(Date.fromISOFormatted(string: "2026-12-01T05:47:01.123Z"))
        XCTAssertNil(Date.fromISOFormatted(string: "2026-13-01T05:47:01-0600"))
        XCTAssertNil(Date.fromISOFormatted(string: "not a date"))
    }
}
