//
//  ScreenTests.swift
//  AcheronTests
//

#if os(iOS) && !targetEnvironment(macCatalyst)
import UIKit
import XCTest
@testable import Acheron

final class ScreenTests: XCTestCase {
    /// An iPhone Duo hands its window the outer screen closed (466×678), a pillarbox on the inner one when the app
    /// requires full screen (469×669), and the whole inner screen, held sideways, when it doesn't (951×669).
    /// Screen takes each shape as the window has it and keeps the scale launch gave it throughout.
    func test_resizeFollowsTheWindowAndKeepsTheScale() {
        let launch: Screen = Screen.current
        defer { Screen.current = launch }
        let s: CGFloat = Screen.s

        let shapes: [(CGSize, Screen.Ratio)] = [
            (CGSize(width: 466, height: 678), .rat067),
            (CGSize(width: 469, height: 669), .rat067),
            (CGSize(width: 951, height: 669), .rat143),
        ]
        for (size, ratio) in shapes {
            Screen.resize(to: size)
            XCTAssertEqual(Screen.size, size)
            XCTAssertEqual(Screen.dimensions, .dimOther, "\(size)")
            XCTAssertEqual(Screen.ratio, ratio, "\(size)")
            XCTAssertEqual(Screen.s, s, "\(size)")
        }

        Screen.resize(to: CGSize(width: launch.width, height: launch.height))
        XCTAssertEqual(Screen.dimensions, launch.dimensions)
        XCTAssertEqual(Screen.ratio, launch.ratio)
        XCTAssertEqual(Screen.s, s)
    }
}
#endif
