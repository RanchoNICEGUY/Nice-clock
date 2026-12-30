import AppKit
import Combine
import Foundation
import SwiftUI
import XCTest
@testable import ClockApp

final class ClockAppTests: XCTestCase {
    func testNoWindowCommands() throws {
        XCTAssertEqual(ClockCommand(arguments: []), .app)
        XCTAssertEqual(ClockCommand(arguments: ["--help"]), .help)
        let pm = try XCTUnwrap(ClockReadout(time: "13:07:02", is24Hour: false))
        XCTAssertEqual(ClockCommand(arguments: ["--preview", "13:07:02", "--12h"]), .preview(pm))
        for args in [["--preview"], ["--12h"], ["--preview", "20:08:56", "extra"],
                     ["--preview", "20:08:56", "--12h", "extra"], ["--unknown"]] {
            XCTAssertEqual(ClockCommand(arguments: args), .invalid)
        }
    }

    func testStrictClockInput() {
        for text in ["", "00:00", "5:00:00", "00:00:0", "00:00:000", "00:00:00\n",
                     "24:00:00", "23:60:00", "23:59:60", "20:-1:30", "１２:00:00",
                     "2X:00:00", "00.00.00", "<svg/>", " 10:00:00", "08:00:00 "] {
            XCTAssertNil(ClockReadout(time: text, is24Hour: true))
            XCTAssertEqual(ClockCommand(arguments: ["--preview", text]), .invalid)
        }
    }

    func testMidnightNoonAndLeadingZeros() throws {
        let examples = [
            ("00:00:00", "上午 12:00:00"), ("00:09:05", "上午 12:09:05"),
            ("09:07:01", "上午 09:07:01"), ("11:59:59", "上午 11:59:59"),
            ("12:00:00", "下午 12:00:00"), ("13:04:09", "下午 01:04:09"),
            ("23:59:59", "下午 11:59:59")
        ]
        for (raw, expected) in examples {
            XCTAssertEqual(ClockReadout(time: raw, is24Hour: true)?.label, raw)
            let readout = try XCTUnwrap(ClockReadout(time: raw, is24Hour: false))
            XCTAssertEqual(readout.label, expected)
            XCTAssertEqual(readout.digits, expected.compactMap { $0.wholeNumberValue })
        }
    }

    func testLocalCalendarAtDayBoundary() throws {
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))
        var east = utc
        east.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 8 * 3600))
        let time = Date(timeIntervalSince1970: 16 * 3600)
        XCTAssertEqual(ClockReadout(date: time, calendar: utc, is24Hour: true).label, "16:00:00")
        XCTAssertEqual(ClockReadout(date: time, calendar: east, is24Hour: true).label, "00:00:00")
        XCTAssertEqual(ClockReadout(date: time.addingTimeInterval(-1), calendar: east,
                                     is24Hour: true).label, "23:59:59")
    }

    func testAllDigitsAndGridBounds() throws {
        XCTAssertEqual(ClockFace.delta.count, 10)
        XCTAssertEqual(ClockFace.count, 144)
        XCTAssertTrue(ClockFace.delta.allSatisfy { $0.count == 24 })
        for size in [ClockLayout.initialSize, CGSize(width: 500, height: 160),
                     CGSize(width: 2000, height: 160), CGSize(width: 500, height: 720)] {
            let layout = ClockLayout(size: size)
            let bounds = CGRect(origin: .zero, size: size)
                .insetBy(dx: layout.lineWidth / 2, dy: layout.lineWidth / 2)
            var centers = Set<String>()
            for index in 0..<ClockFace.count {
                for digit in ClockFace.delta {
                    let dial = layout.dial(at: index, value: digit[index % 24])
                    XCTAssertTrue(bounds.contains(dial.minute))
                    XCTAssertTrue(bounds.contains(dial.hour))
                    centers.insert("\(dial.center.x),\(dial.center.y)")
                }
            }
            XCTAssertEqual(centers.count, 144)
        }
    }

    func testClockHandLengthsAndAngles() {
        let layout = ClockLayout(size: ClockLayout.initialSize)
        let zero = layout.dial(at: 0, value: 0)
        let quarter = layout.dial(at: 0, value: 15)
        XCTAssertEqual(zero.minute.x, zero.center.x, accuracy: 0.0001)
        XCTAssertLessThan(zero.minute.y, zero.center.y)
        XCTAssertEqual(quarter.minute.y, quarter.center.y, accuracy: 0.0001)
        XCTAssertGreaterThan(quarter.minute.x, quarter.center.x)
        XCTAssertEqual(zero.center.y - zero.hour.y, (zero.center.y - zero.minute.y) * 0.8, accuracy: 0.0001)
    }

    func testMotionEndsAndSleepsUntilWallSecond() {
        let move = ClockTransition(start: [180, 540], target: [540, 180], began: 9, duration: 0.65)
        XCTAssertEqual(move.values(at: 8), [180, 540])
        XCTAssertEqual(move.values(at: 9), [180, 540])
        XCTAssertGreaterThan(move.values(at: 9.2)[0], 180)
        XCTAssertLessThan(move.values(at: 9.2)[1], 540)
        XCTAssertEqual(move.values(at: 9.65), [540, 180])
        XCTAssertEqual(move.nextDelay(at: 9.1, wallSeconds: 123.1), 1.0 / 60, accuracy: 0.00001)
        XCTAssertEqual(move.nextDelay(at: 9.1, wallSeconds: 123.999), 0.001, accuracy: 0.00001)
        XCTAssertEqual(move.nextDelay(at: 9.65, wallSeconds: 123.65), 0.35, accuracy: 0.00001)
        XCTAssertEqual(move.nextDelay(at: 10, wallSeconds: 124), 1, accuracy: 0.00001)
    }

    func testReduceMotionIsInstant() {
        let still = ClockTransition(start: [180], target: [360], began: 2, duration: 0)
        XCTAssertEqual(still.values(at: 2), [360])
        XCTAssertEqual(still.nextDelay(at: 2, wallSeconds: 8.25), 0.75)
    }

    func testReadmePreviewMatchesExecutable() throws {
        let readout = try XCTUnwrap(ClockReadout(time: "20:08:56", is24Hour: true))
        let svg = ClockPreview.svg(for: readout)
        XCTAssertEqual(svg.components(separatedBy: "<path d=").count - 1, 144)
        XCTAssertTrue(svg.contains(#"<rect width="820" height="240""#))
        XCTAssertTrue(svg.contains("20:08:56"))
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("docs/clock-face.svg")
        XCTAssertEqual(try String(contentsOf: file, encoding: .utf8), svg + "\n")
    }

    @MainActor
    func testDisplayModeChangePublishesOneFrameAndStops() {
        let model = ClockDataModel()
        model.reduceMotion = true
        model.startClockTimer()
        defer { model.stopClockTimer() }
        var count = 0
        let subscription = model.$frame.dropFirst().sink { _ in count += 1 }
        defer { subscription.cancel() }
        model.is24HourFormat = false
        XCTAssertEqual(count, 1)
        XCTAssertTrue(model.frame.label.hasPrefix("上午 ") || model.frame.label.hasPrefix("下午 "))
        model.stopClockTimer()
        model.is24HourFormat = true
        XCTAssertEqual(count, 1)
        model.startClockTimer()
        XCTAssertEqual(count, 2)
        XCTAssertEqual(model.frame.label.utf8.count, 8)
    }

    @MainActor
    func testSwiftUICanvasRendersOffscreen() throws {
        let readout = try XCTUnwrap(ClockReadout(time: "20:08:56", is24Hour: true))
        let model = ClockDataModel(initial: readout)
        XCTAssertEqual(model.frame.values.count, 144)
        for theme in ClockTheme.allCases {
            model.currentTheme = theme
            let view = ClockCanvasView(model: model).frame(width: 820, height: 240)
            let renderer = ImageRenderer(content: view)
            let image = try XCTUnwrap(renderer.cgImage, "主题应可离屏绘制")
            XCTAssertEqual(image.width, 820)
            XCTAssertEqual(image.height, 240)
            let grid = ClockLayout(size: ClockLayout.initialSize)
            let bitmap = NSBitmapImageRep(cgImage: image)
            let background = try XCTUnwrap(bitmap.colorAt(x: 15, y: 120)?.usingColorSpace(.sRGB))
            for (index, value) in model.frame.values.enumerated() {
                let center = grid.dial(at: index, value: value).center
                let pixel = bitmap.colorAt(x: Int(center.x), y: Int(center.y))
                let ink = try XCTUnwrap(pixel?.usingColorSpace(.sRGB))
                let delta = max(abs(ink.redComponent - background.redComponent),
                                abs(ink.greenComponent - background.greenComponent),
                                abs(ink.blueComponent - background.blueComponent))
                XCTAssertGreaterThan(delta, 0.3, "表盘中心应与背景有可见色差")
            }
        }
    }
}
