// SPDX-License-Identifier: MPL-2.0
// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
import XCTest

/// Sets Settings > Display & Brightness > Auto-Lock to Never, then reads it back after a relaunch of Settings.
/// Measured on an iPad (iPadOS 27.2.1, Xcode 26.6). The labels are English: another device language needs them changed.
final class AutoLockNeverTests: XCTestCase {
    private let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")

    func testAutoLockIsNever() throws {
        continueAfterFailure = false
        settings.terminate()
        settings.launch()
        tapRow("Display & Brightness")
        tapRow("Auto-Lock")
        // The Never cell has the identifier "-1" (the minutes cells have seconds: "120", "300", ...).
        let never = settings.cells["-1"]
        XCTAssertTrue(never.waitForExistence(timeout: 10), "no Never cell\n\(settings.debugDescription)")
        for _ in 0..<3 where !never.isSelected {
            sleep(1)
            never.tap()
        }
        XCTAssertTrue(never.isSelected, "Never is not selected\n\(never.debugDescription)")
        // Settings keeps the choice only after Back. A relaunch straight after the tap read 15 minutes again.
        // On an iPad the first navigation bar is the sidebar's, so name the bar of the list.
        settings.navigationBars["Auto-Lock"].buttons.firstMatch.tap()
        let row = settings.cells["AUTOLOCK"]
        let shown = expectation(for: NSPredicate(format: "label == %@", "Auto-Lock, Never"), evaluatedWith: row)
        wait(for: [shown], timeout: 10)
        sleep(3)
        settings.terminate()
        settings.launch()
        tapRow("Display & Brightness")
        XCTAssertTrue(scrollTo(row, label: "Auto-Lock, Never"), "no Auto-Lock row\n\(settings.debugDescription)")
        XCTAssertEqual(row.label, "Auto-Lock, Never", "Auto-Lock is not Never after a relaunch")
    }

    /// Taps the cell, button or text labelled [label], scrolling the list that holds it until it is hittable.
    private func tapRow(_ label: String, file: StaticString = #filePath, line: UInt = #line) {
        let types = [XCUIElement.ElementType.cell, .button, .staticText].map(\.rawValue)
        let element = settings.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@ AND elementType IN %@", label, types))
            .firstMatch
        XCTAssertTrue(scrollTo(element, label: label), "no \(label)\n\(settings.debugDescription)", file: file, line: line)
        element.tap()
    }

    /// An iPad shows a sidebar and a detail list side by side, so this scrolls the list that holds [label].
    private func scrollTo(_ element: XCUIElement, label: String) -> Bool {
        guard element.waitForExistence(timeout: 10) else { return false }
        let has = NSPredicate(format: "label == %@", label)
        let list = [settings.collectionViews, settings.tables]
            .map { $0.containing(has).firstMatch }
            .first { $0.exists }
        for _ in 0..<8 where !element.isHittable {
            (list ?? settings.windows.firstMatch).swipeUp()
        }
        return element.isHittable
    }
}
