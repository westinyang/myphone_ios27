import XCTest

final class PhoneUITests: XCTestCase {
    @MainActor
    private func launch(reset: Bool = true) -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = reset ? ["--reset-identifiers"] : []
        app.launch()
        return app
    }

    @MainActor
    private func element(_ app: XCUIApplication, _ identifier: String) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    @MainActor
    private func tapKeys(_ app: XCUIApplication, _ keys: String) {
        for character in keys {
            let identifier: String
            switch character {
            case "*": identifier = "key-star"
            case "#": identifier = "key-hash"
            default: identifier = "key-\(character)"
            }

            let key = app.buttons[identifier]
            XCTAssertTrue(key.waitForExistence(timeout: 3), "Missing \(identifier)")
            key.tap()
        }
    }

    @MainActor
    private func attachScreenshot(_ app: XCUIApplication, named name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    private func clearDialer(_ app: XCUIApplication) {
        let delete = app.buttons["delete-button"]
        if delete.exists {
            delete.press(forDuration: 0.7)
        }
        XCTAssertFalse(element(app, "dialer-number").waitForExistence(timeout: 1.5))
    }

    @MainActor
    private func openIdentifiersSheet(_ app: XCUIApplication) {
        tapKeys(app, "*#06#")
        XCTAssertTrue(app.buttons["identifiers-close"].waitForExistence(timeout: 5))
    }

    @MainActor
    private func openEditor(_ app: XCUIApplication) {
        tapKeys(app, "*#0000#")
        XCTAssertTrue(app.buttons["identifiers-save"].waitForExistence(timeout: 5))
    }

    @MainActor
    func testDialerEntryDeleteAndLongPress() throws {
        let app = launch()
        let screen = app.windows.firstMatch.frame

        for identifier in [
            "key-1", "key-2", "key-3", "key-4", "key-5", "key-6",
            "key-7", "key-8", "key-9", "key-star", "key-0", "key-hash",
        ] {
            let key = app.buttons[identifier]
            XCTAssertTrue(key.waitForExistence(timeout: 3), "Missing \(identifier)")
            XCTAssertTrue(key.isHittable, "\(identifier) is not hittable")
            XCTAssertTrue(screen.contains(key.frame), "\(identifier) is outside the screen")
        }

        XCTAssertTrue(app.buttons["call-button"].isHittable)
        XCTAssertTrue(element(app, "tab-calls").exists)
        XCTAssertTrue(element(app, "tab-contacts").exists)
        XCTAssertTrue(element(app, "tab-keypad").exists)
        XCTAssertTrue(element(app, "tab-search").exists)
        attachScreenshot(app, named: "idle")

        tapKeys(app, "*#")
        let number = element(app, "dialer-number")
        XCTAssertTrue(number.waitForExistence(timeout: 2))
        XCTAssertEqual(number.label, "*#")
        XCTAssertTrue(app.buttons["delete-button"].isHittable)
        XCTAssertTrue(app.buttons["contact-button"].waitForExistence(timeout: 2))
        attachScreenshot(app, named: "input")

        tapKeys(app, "0000")
        XCTAssertEqual(number.label, "*#0000")
        attachScreenshot(app, named: "input-target")

        app.buttons["call-button"].tap()
        XCTAssertFalse(app.alerts.firstMatch.waitForExistence(timeout: 1))
        XCTAssertEqual(number.label, "*#0000")

        app.buttons["delete-button"].tap()
        XCTAssertEqual(element(app, "dialer-number").label, "*#000")
        app.buttons["delete-button"].tap()
        XCTAssertEqual(element(app, "dialer-number").label, "*#00")

        tapKeys(app, "12345678")
        let beforeRepeating = number.label
        app.buttons["delete-button"].press(forDuration: 0.4)
        let afterRepeating = number.exists ? number.label : ""
        XCTAssertGreaterThan(afterRepeating.count, 0, "Long press must not clear everything")
        XCTAssertLessThanOrEqual(
            afterRepeating.count,
            beforeRepeating.count - 3,
            "Long press should keep deleting rapidly"
        )

        app.buttons["delete-button"].press(forDuration: 1.0)
        XCTAssertFalse(element(app, "dialer-number").waitForExistence(timeout: 2))

        let zero = app.buttons["key-0"]
        zero.press(forDuration: 0.7)
        XCTAssertTrue(element(app, "dialer-number").waitForExistence(timeout: 2))
        XCTAssertEqual(element(app, "dialer-number").label, "+")

        app.buttons["delete-button"].press(forDuration: 1.0)
        XCTAssertFalse(element(app, "dialer-number").waitForExistence(timeout: 2))
        XCTAssertEqual(app.state, .runningForeground)
    }

    @MainActor
    func testIdentifiersSheetIsOneShotAndCanReopen() throws {
        let app = launch()
        openIdentifiersSheet(app)

        XCTAssertTrue(element(app, "identifiers-heading").exists)
        XCTAssertEqual(
            element(app, "identifiers-imei-label").label,
            "IMEI 000000000000001"
        )
        XCTAssertEqual(
            element(app, "identifiers-imei2-label").label,
            "IMEI2 000000000000002"
        )
        attachScreenshot(app, named: "identifiers")

        app.buttons["identifiers-close"].tap()
        XCTAssertFalse(app.buttons["identifiers-close"].waitForExistence(timeout: 2))
        XCTAssertFalse(element(app, "dialer-number").waitForExistence(timeout: 1.5))
        XCTAssertFalse(app.buttons["delete-button"].exists)
        XCTAssertFalse(app.buttons["identifiers-close"].waitForExistence(timeout: 0.8))

        openIdentifiersSheet(app)
        app.buttons["identifiers-close"].tap()
        XCTAssertFalse(app.buttons["identifiers-close"].waitForExistence(timeout: 2))
    }

    @MainActor
    func testIdentifiersSheetDismissesOnUpwardSwipe() throws {
        let app = launch()
        openIdentifiersSheet(app)

        // A normal upward swipe over the card must dismiss it.
        let bodyStart = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8))
        let bodyEnd = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
        bodyStart.press(forDuration: 0.05, thenDragTo: bodyEnd)
        XCTAssertFalse(app.buttons["identifiers-close"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.state, .runningForeground)
        XCTAssertFalse(element(app, "dialer-number").waitForExistence(timeout: 1))

        // Also start on the bottom home-indicator edge. This must dismiss the
        // sheet rather than taking the Home gesture to the Home Screen.
        openIdentifiersSheet(app)
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.985))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        start.press(forDuration: 0.05, thenDragTo: end)

        XCTAssertFalse(app.buttons["identifiers-close"].waitForExistence(timeout: 2))
        XCTAssertEqual(app.state, .runningForeground)
        XCTAssertFalse(element(app, "dialer-number").waitForExistence(timeout: 1))
        XCTAssertTrue(app.buttons["call-button"].isHittable)
    }

    @MainActor
    func testCancelDiscardsEditorChanges() throws {
        let app = launch()
        openEditor(app)

        let imei1 = element(app, "identifier-imei1")
        let original = imei1.value as? String
        XCTAssertEqual(original, "000000000000001")
        XCTAssertFalse(element(app, "identifier-sn").exists)
        XCTAssertFalse(
            app.staticTexts.containing(
                NSPredicate(format: "label CONTAINS %@", "这些值只保存在")
            ).firstMatch.exists
        )

        imei1.tap()
        imei1.typeText("9")
        if app.buttons["keyboard-done"].exists {
            app.buttons["keyboard-done"].tap()
        }
        app.buttons["identifiers-cancel"].tap()
        XCTAssertFalse(app.buttons["identifiers-save"].waitForExistence(timeout: 2))

        clearDialer(app)
        openEditor(app)
        XCTAssertEqual(element(app, "identifier-imei1").value as? String, original)
    }

    @MainActor
    func testEditorValidatesSavesAndPersists() throws {
        let app = launch()
        openEditor(app)

        let imei1 = element(app, "identifier-imei1")
        let imei2 = element(app, "identifier-imei2")
        let save = app.buttons["identifiers-save"]

        XCTAssertFalse(element(app, "identifier-sn").exists)
        XCTAssertEqual(imei1.value as? String, "000000000000001")
        XCTAssertEqual(imei2.value as? String, "000000000000002")
        XCTAssertTrue(save.isEnabled)

        imei1.tap()
        imei1.typeText("9")
        XCTAssertTrue(element(app, "error-imei1").waitForExistence(timeout: 2))
        XCTAssertFalse(save.isEnabled)

        imei1.typeText(XCUIKeyboardKey.delete.rawValue)
        XCTAssertFalse(element(app, "error-imei1").waitForExistence(timeout: 1))
        XCTAssertTrue(save.isEnabled)

        let keyboardDone = app.buttons["keyboard-done"]
        if keyboardDone.exists {
            keyboardDone.tap()
        }

        imei2.coordinate(withNormalizedOffset: CGVector(dx: 0.96, dy: 0.5)).tap()
        imei2.typeText(XCUIKeyboardKey.delete.rawValue)
        imei2.typeText("9")
        if keyboardDone.exists {
            keyboardDone.tap()
        }

        XCTAssertTrue(save.isEnabled)
        save.tap()
        XCTAssertFalse(save.waitForExistence(timeout: 3))

        clearDialer(app)
        openIdentifiersSheet(app)
        XCTAssertEqual(
            element(app, "identifiers-imei-label").label,
            "IMEI 000000000000001"
        )
        XCTAssertEqual(
            element(app, "identifiers-imei2-label").label,
            "IMEI2 000000000000009"
        )
        app.buttons["identifiers-close"].tap()
        XCTAssertFalse(app.buttons["identifiers-close"].waitForExistence(timeout: 2))

        clearDialer(app)
        openEditor(app)
        XCTAssertEqual(element(app, "identifier-imei1").value as? String, "000000000000001")
        XCTAssertEqual(element(app, "identifier-imei2").value as? String, "000000000000009")
        XCTAssertFalse(element(app, "identifier-sn").exists)

        app.terminate()
        app.launchArguments = []
        app.launch()
        openIdentifiersSheet(app)
        XCTAssertEqual(
            element(app, "identifiers-imei2-label").label,
            "IMEI2 000000000000009"
        )
        XCTAssertEqual(app.state, .runningForeground)
    }

    @MainActor
    func testLayoutSmoke() throws {
        let app = launch()
        XCTAssertEqual(app.state, .runningForeground)

        for identifier in [
            "key-1", "key-2", "key-3", "key-4", "key-5", "key-6",
            "key-7", "key-8", "key-9", "key-star", "key-0", "key-hash",
        ] {
            let key = app.buttons[identifier]
            XCTAssertTrue(key.waitForExistence(timeout: 3), "Missing \(identifier)")
            XCTAssertTrue(key.isHittable, "\(identifier) is not hittable")
        }
        XCTAssertTrue(app.buttons["call-button"].isHittable)
        XCTAssertTrue(element(app, "tab-calls").exists)
        XCTAssertTrue(element(app, "tab-contacts").exists)
        XCTAssertTrue(element(app, "tab-keypad").exists)
        XCTAssertTrue(element(app, "tab-search").exists)
        attachScreenshot(app, named: "layout-idle")

        tapKeys(app, "*#")
        XCTAssertTrue(element(app, "dialer-number").waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["delete-button"].isHittable)
        XCTAssertTrue(app.buttons["contact-button"].waitForExistence(timeout: 2))
        attachScreenshot(app, named: "layout-input")

        tapKeys(app, "06#")
        XCTAssertTrue(app.buttons["identifiers-close"].waitForExistence(timeout: 5))
        XCTAssertTrue(element(app, "identifiers-imei-label").exists)
        attachScreenshot(app, named: "layout-identifiers")
        app.buttons["identifiers-close"].tap()
        XCTAssertFalse(app.buttons["identifiers-close"].waitForExistence(timeout: 2))

        // Keep a Home Screen capture so the rendered app icon can be compared
        // with the system Phone icon instead of only checking the source PNG.
        XCUIDevice.shared.press(.home)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        XCTAssertTrue(springboard.wait(for: .runningForeground, timeout: 5))
        Thread.sleep(forTimeInterval: 1.5)
        let homeScreenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        homeScreenshot.name = "home-icon"
        homeScreenshot.lifetime = .keepAlways
        add(homeScreenshot)
    }
}
