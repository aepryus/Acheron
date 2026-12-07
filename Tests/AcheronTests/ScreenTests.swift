//
//  ScreenTests.swift
//  AcheronTests
//

#if os(iOS) && !targetEnvironment(macCatalyst)
import UIKit
import XCTest
@testable import Acheron

final class ScreenTests: XCTestCase {
    /// An iPhone Duo hands its window the outer screen closed (466×678) and the inner one open (951×669, or
    /// 669×951 held tall). Screen is an iPhone closed and an iPad open, with the scale each would have had at
    /// launch, and goes back to what it was when the phone closes.
    func test_resizeMakesWhatLaunchWouldHave() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .phone, "a phone's Screen: an iPad is an iPad at any size")
        let launch: Screen = Screen.current
        defer { Screen.current = launch }

        // References go on the Screen resize made, so launch's own is put back untouched.
        Screen.resize(to: CGSize(width: 466, height: 678))
        Screen.setReferenceWidth(iPhone: 402, iPad: 768)
        XCTAssertEqual(Screen.model, .iPhone)
        XCTAssertEqual(Screen.size, CGSize(width: 466, height: 678))
        XCTAssertEqual(Screen.dimensions, .dimOther)
        XCTAssertEqual(Screen.ratio, .rat067)
        XCTAssertEqual(Screen.s, 466/402, accuracy: 0.0001)

        for open: CGSize in [CGSize(width: 951, height: 669), CGSize(width: 669, height: 951)] {
            Screen.resize(to: open)
            XCTAssertEqual(Screen.model, .iPad, "\(open)")
            XCTAssertEqual(Screen.size, CGSize(width: 951, height: 669), "\(open)")
            XCTAssertEqual(Screen.dimensions, .dimOther, "\(open)")
            XCTAssertEqual(Screen.ratio, .rat143, "\(open)")
            XCTAssertEqual(Screen.s, 669/768, accuracy: 0.0001, "\(open)")
        }

        Screen.resize(to: CGSize(width: 466, height: 678))
        XCTAssertEqual(Screen.model, .iPhone)
        XCTAssertEqual(Screen.s, 466/402, accuracy: 0.0001)

        // The references set before a fold are the ones in force after it.
        Screen.setReferenceWidth(iPhone: 375, iPad: 1024)
        Screen.resize(to: CGSize(width: 951, height: 669))
        XCTAssertEqual(Screen.s, 669/1024, accuracy: 0.0001)
        Screen.resize(to: CGSize(width: 466, height: 678))
        XCTAssertEqual(Screen.s, 466/375, accuracy: 0.0001)
    }

    /// Every other iPhone is an iPhone at its own size, as before.
    func test_resizeLeavesAnOrdinaryPhoneAPhone() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .phone, "a phone's Screen: an iPad is an iPad at any size")
        let launch: Screen = Screen.current
        defer { Screen.current = launch }

        Screen.resize(to: CGSize(width: 440, height: 956))
        XCTAssertEqual(Screen.model, .iPhone)
        XCTAssertEqual(Screen.dimensions, .dim440x956)
        XCTAssertEqual(Screen.ratio, .rat046)

        Screen.resize(to: CGSize(width: launch.width, height: launch.height))
        XCTAssertEqual(Screen.model, launch.model)
        XCTAssertEqual(Screen.dimensions, launch.dimensions)
        XCTAssertEqual(Screen.ratio, launch.ratio)
        XCTAssertEqual(Screen.s, launch.s, accuracy: 0.0001)
    }
}
#endif
