import XCTest

final class TrackMyWorkoutsUITests: XCTestCase {
    private let shotDir = URL(fileURLWithPath: "/tmp/tmw_shots")

    override func setUpWithError() throws {
        continueAfterFailure = true
        try? FileManager.default.createDirectory(at: shotDir, withIntermediateDirectories: true)
    }

    // MARK: - Helpers

    private func shot(_ name: String) {
        let data = XCUIScreen.main.screenshot().pngRepresentation
        try? data.write(to: shotDir.appendingPathComponent(name + ".png"))
    }

    private func log(_ line: String) {
        let url = shotDir.appendingPathComponent("results.txt")
        let text = line + "\n"
        if let handle = try? FileHandle(forWritingTo: url) {
            handle.seekToEndOfFile()
            handle.write(text.data(using: .utf8) ?? Data())
            try? handle.close()
        } else {
            try? text.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    private func dumpTree(_ element: XCUIElement, _ name: String) {
        try? element.debugDescription.write(to: shotDir.appendingPathComponent(name + ".txt"), atomically: true, encoding: .utf8)
    }

    private func tapButton(_ labels: [String], in apps: [XCUIApplication], timeout: TimeInterval = 60) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            for app in apps {
                for label in labels {
                    let b = app.buttons[label]
                    if b.exists && b.isHittable {
                        b.tap()
                        return true
                    }
                }
            }
            Thread.sleep(forTimeInterval: 1.0)
        }
        return false
    }

    private func scrollTo(_ app: XCUIApplication, _ element: XCUIElement, maxSwipes: Int = 8) -> Bool {
        for _ in 0..<maxSwipes {
            if element.exists && element.isHittable { return true }
            app.swipeUp()
            Thread.sleep(forTimeInterval: 1.2)
        }
        return element.exists && element.isHittable
    }

    // MARK: - 4. Denied Health during onboarding, then dashboard notice

    func test01_HealthDeniedOnboarding() {
        let app = XCUIApplication()
        app.launch()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let health = XCUIApplication(bundleIdentifier: "com.apple.Health")
        Thread.sleep(forTimeInterval: 4)
        shot("01-launch")
        dumpTree(app, "01-launch-tree")

        let agree = app.buttons["I agree to the Terms of Use, Privacy Policy and Health Disclaimer"]
        if agree.waitForExistence(timeout: 25) {
            shot("01-legal-gate")
            agree.tap()
            let gateContinue = tapButton(["Continue"], in: [app], timeout: 25)
            log("CHECK legal-gate-accept: \(gateContinue ? "PASS" : "FAIL")")
            Thread.sleep(forTimeInterval: 4)
        }

        let welcomeContinue = tapButton(["Continue"], in: [app], timeout: 120)
        log("CHECK onboarding-welcome-continue: \(welcomeContinue ? "PASS" : "FAIL")")
        Thread.sleep(forTimeInterval: 3)
        shot("01-permissions-step")

        let permissionsContinue = tapButton(["Continue"], in: [app], timeout: 60)
        log("CHECK onboarding-permissions-continue: \(permissionsContinue ? "PASS" : "FAIL")")
        Thread.sleep(forTimeInterval: 10)
        shot("01-health-sheet")

        let denied = tapButton(["Don’t Allow", "Don't Allow", "Not Now"], in: [springboard, health, app], timeout: 45)
        log("CHECK health-deny-tap: \(denied ? "PASS" : "FAIL")")
        if !denied {
            dumpTree(springboard, "01-springboard-tree")
            dumpTree(health, "01-health-tree")
            dumpTree(app, "01-app-tree")
        }
        Thread.sleep(forTimeInterval: 4)
        shot("01-after-deny")

        let start = tapButton(["Start Lifting"], in: [app], timeout: 60)
        log("CHECK onboarding-start-lifting: \(start ? "PASS" : "FAIL")")
        Thread.sleep(forTimeInterval: 8)
        shot("01-dashboard")

        let notice = app.staticTexts["Health data is missing"]
        let appeared = notice.waitForExistence(timeout: 90)
        log("CHECK denied-health-notice: \(appeared ? "PASS" : "FAIL")")
        if !appeared {
            dumpTree(app, "01-dashboard-tree")
        }
        shot("01-denied-health-dashboard")
    }

    // MARK: - 1. Widgets on the home screen

    private func logLabels(_ app: XCUIApplication, _ tag: String, _ kind: String, limit: Int = 40) {
        let elements: [XCUIElement]
        switch kind {
        case "buttons": elements = app.buttons.allElementsBoundByIndex
        case "cells": elements = app.cells.allElementsBoundByIndex
        case "staticTexts": elements = app.staticTexts.allElementsBoundByIndex
        default: elements = app.descendants(matching: .any).allElementsBoundByIndex
        }
        let labels = elements.prefix(limit).map { "\($0.label) [\($0.identifier)]" }
        log("\(tag) \(kind): " + labels.joined(separator: " | "))
    }

    func test02_AddWidgetsOnHomeScreen() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 3)
        shot("02-home")

        let icon = springboard.icons.firstMatch
        if icon.waitForExistence(timeout: 20) {
            icon.press(forDuration: 1.5)
            Thread.sleep(forTimeInterval: 2)
            shot("02-icon-menu")
            logLabels(springboard, "02-icon-menu", "buttons")
            let edit = springboard.buttons["Edit Home Screen"]
            if edit.exists && edit.isHittable {
                edit.tap()
                log("CHECK icon-menu-edit: PASS")
            } else {
                log("CHECK icon-menu-edit: FAIL")
            }
        } else {
            log("CHECK home-icons: FAIL")
        }
        Thread.sleep(forTimeInterval: 3)
        shot("02-editmode")
        logLabels(springboard, "02-editmode", "buttons")

        let plus = springboard.buttons["Add Widget"]
        if plus.exists && plus.isHittable {
            plus.tap()
            log("CHECK editmode-add-widget-button: PASS")
        } else {
            log("CHECK editmode-add-widget-button: FAIL")
        }
        Thread.sleep(forTimeInterval: 4)
        shot("02-gallery")
        logLabels(springboard, "02-gallery", "buttons")

        let search = springboard.searchFields.firstMatch
        if search.waitForExistence(timeout: 15) {
            log("CHECK gallery-search-field: PASS")
            search.tap()
            Thread.sleep(forTimeInterval: 1)
            search.typeText("Track My Workouts")
            Thread.sleep(forTimeInterval: 4)
            shot("02-search")
            logLabels(springboard, "02-search", "buttons")
            logLabels(springboard, "02-search", "staticTexts")
            logLabels(springboard, "02-search", "cells")
        } else {
            log("CHECK gallery-search-field: FAIL")
        }
    }

    // MARK: - 3. StoreKit purchase, cancel and restore

    func test03_StoreKitFlow() {
        let app = XCUIApplication()
        app.launch()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        Thread.sleep(forTimeInterval: 6)
        shot("03-launch")

        let tab = tapButton(["Membership"], in: [app], timeout: 120)
        log("CHECK storekit-membership-tab: \(tab ? "PASS" : "FAIL")")
        Thread.sleep(forTimeInterval: 4)
        shot("03-membership")

        let manage = tapButton(["Manage Subscription"], in: [app], timeout: 40)
        log("CHECK storekit-open-paywall: \(manage ? "PASS" : "FAIL")")
        Thread.sleep(forTimeInterval: 8)
        shot("03-paywall")

        let restore = app.buttons["Restore Purchases"]
        let reached = scrollTo(app, restore)
        log("CHECK storekit-checkout-buttons-visible: \(reached ? "PASS" : "FAIL")")
        shot("03-paywall-bottom")
        if !reached {
            dumpTree(app, "03-paywall-tree")
            return
        }

        // (a) Restore with no purchases
        restore.tap()
        Thread.sleep(forTimeInterval: 6)
        shot("03-restore-none")
        let noneFound = app.staticTexts["No active purchases were found for this Apple ID."].exists
        log("CHECK storekit-restore-none: \(noneFound ? "PASS" : "FAIL")")
        if !noneFound {
            dumpTree(app, "03-restore-none-tree")
        }

        // (b) Purchase, then cancel in the store sheet
        let subscribe = app.buttons["Subscribe"]
        if scrollTo(app, subscribe) {
            subscribe.tap()
            Thread.sleep(forTimeInterval: 10)
            shot("03-store-sheet")
            dumpTree(springboard, "03-store-sheet-springboard-tree")
            dumpTree(app, "03-store-sheet-app-tree")
        } else {
            log("CHECK storekit-subscribe-visible: FAIL")
        }
    }
}
