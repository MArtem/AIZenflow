import XCTest

/// Smoke UI coverage for the app root, shell, and news feed entry states.
@MainActor
final class TchopAppUITests: XCTestCase {
    private let launchTimeout: TimeInterval = 15
    private let reqResEmail = "eve.holt@reqres.in"
    private let reqResPassword = "pistol"

    /// Verifies unauthenticated launch shows the login screen.
    func testSignedOutLaunchShowsLoginScreen() {
        let application = makeApplication(authenticated: false)

        application.launch()

        XCTAssertTrue(element("login.screen", in: application).waitForExistence(timeout: launchTimeout))
    }

    /// Verifies authenticated launch shows the root shell container.
    func testAuthenticatedLaunchShowsShellScreen() {
        let application = makeApplication(authenticated: true)

        application.launch()

        XCTAssertTrue(element("shell.screen", in: application).waitForExistence(timeout: launchTimeout))
    }

    /// Verifies authenticated launch lands on the news feed baseline.
    func testAuthenticatedLaunchShowsNewsFeed() {
        let application = makeApplication(authenticated: true)

        application.launch()

        XCTAssertTrue(element("news.feed", in: application).waitForExistence(timeout: launchTimeout))
    }

    /// Verifies the primary composer flow publishes a text card into the feed.
    func testAuthenticatedUserCanPublishTextCardIntoFeed() {
        let application = makeApplication(authenticated: true)
        let cardText = "P0 UI composer text card"

        application.launch()

        XCTAssertTrue(element("news.feed", in: application).waitForExistence(timeout: launchTimeout))

        publishTextCard(cardText, in: application)

        XCTAssertTrue(application.staticTexts[cardText].waitForExistence(timeout: launchTimeout))
    }

    /// Verifies the personal save-for-later journey, detail navigation, and both unpin entry points.
    func testPinnedCardCanBeOpenedAndRemovedFromEitherTab() {
        continueAfterFailure = false
        let application = makeApplication(authenticated: true)
        let cardText = "Pinned acceptance card"
        application.launch()
        defer { application.terminate() }

        XCTAssertTrue(element("news.feed", in: application).waitForExistence(timeout: launchTimeout))
        publishTextCard(cardText, in: application)

        let saveButton = localizedButton(
            ["Save for later", "Сохранить на потом"],
            in: application
        )
        XCTAssertTrue(saveButton.waitForExistence(timeout: launchTimeout), application.debugDescription)
        saveButton.tap()
        XCTAssertTrue(localizedButton(
            ["Remove from Pinned", "Убрать из закреплённого"],
            in: application
        ).waitForExistence(timeout: launchTimeout))

        localizedButton(["Pinned", "Закреплённое"], in: application).tap()
        XCTAssertTrue(element("pinned.cards", in: application).waitForExistence(timeout: launchTimeout))
        let pinnedCardText = application.staticTexts[cardText].firstMatch
        XCTAssertTrue(pinnedCardText.waitForExistence(timeout: launchTimeout))
        pinnedCardText.tap()
        let detailBackButton = application.navigationBars.buttons.firstMatch
        XCTAssertTrue(detailBackButton.waitForExistence(timeout: launchTimeout))
        detailBackButton.tap()

        let removeFromPinnedButton = localizedButton(
            ["Remove from Pinned", "Убрать из закреплённого"],
            in: application
        )
        XCTAssertTrue(removeFromPinnedButton.waitForExistence(timeout: launchTimeout))
        removeFromPinnedButton.tap()
        XCTAssertTrue(element("pinned.empty", in: application).waitForExistence(timeout: launchTimeout))

        localizedButton(["News", "Новости"], in: application).tap()
        XCTAssertTrue(element("news.feed", in: application).waitForExistence(timeout: launchTimeout))
        let saveAgainButton = localizedButton(
            ["Save for later", "Сохранить на потом"],
            in: application
        )
        XCTAssertTrue(saveAgainButton.waitForExistence(timeout: launchTimeout))
        saveAgainButton.tap()
        let removeFromNewsButton = localizedButton(
            ["Remove from Pinned", "Убрать из закреплённого"],
            in: application
        )
        XCTAssertTrue(removeFromNewsButton.waitForExistence(timeout: launchTimeout))
        removeFromNewsButton.tap()
        XCTAssertTrue(localizedButton(
            ["Save for later", "Сохранить на потом"],
            in: application
        ).waitForExistence(timeout: launchTimeout))

        localizedButton(["Pinned", "Закреплённое"], in: application).tap()
        XCTAssertTrue(element("pinned.empty", in: application).waitForExistence(timeout: launchTimeout))
    }

    /// Verifies the full local Mixes journey and that deleting a Mix preserves its feed card.
    func testMixesJourneyInEnglish() {
        continueAfterFailure = false
        let application = makeApplication(authenticated: true, initialURL: "tchop://news")
        application.launch()
        defer { application.terminate() }

        exerciseMixesJourney(in: application, russian: false)
    }

    /// Verifies the local Mixes journey with Russian copy in one signed-in session.
    func testMixesJourneyInRussian() {
        continueAfterFailure = false
        let application = makeApplication(
            authenticated: true,
            initialURL: "tchop://news",
            localeIdentifier: "ru_RU"
        )
        application.launch()
        defer { application.terminate() }

        exerciseMixesJourney(in: application, russian: true)
    }

    /// Verifies core Mixes actions remain reachable with an accessibility Dynamic Type size.
    func testMixesEditorAndDetailActionsRemainReachableAtLargeText() {
        let application = makeApplication(
            authenticated: true,
            initialURL: "tchop://news",
            contentSizeCategory: "UICTContentSizeCategoryAccessibilityXXXL"
        )
        application.launch()
        defer { application.terminate() }

        XCTAssertTrue(element("news.feed", in: application).waitForExistence(timeout: launchTimeout))
        let cardMarker = "Large text detail card"
        let cardText = cardMarker + " " + String(repeating: "body ", count: 8)
        publishTextCard(cardText, in: application)

        localizedButton(["Mixes", "Подборки"], in: application).tap()
        XCTAssertTrue(element("mixes.root", in: application).waitForExistence(timeout: launchTimeout))
        let createMixButton = element("mixes.state.action", in: application)
        XCTAssertTrue(createMixButton.waitForExistence(timeout: launchTimeout))
        XCTAssertGreaterThanOrEqual(createMixButton.frame.width, 44)
        XCTAssertGreaterThanOrEqual(createMixButton.frame.height, 44)
        createMixButton.tap()

        let titleField = element("mixes.title.field", in: application)
        XCTAssertTrue(titleField.waitForExistence(timeout: launchTimeout))
        XCTAssertTrue(element("mixes.title.save", in: application).isHittable)
        titleField.tap()
        titleField.typeText("Large Text Mix")
        element("mixes.title.save", in: application).tap()

        let addCardsButton = element("mixes.collection.addCards", in: application)
        XCTAssertTrue(addCardsButton.waitForExistence(timeout: launchTimeout))
        XCTAssertTrue(addCardsButton.isHittable)
        addCardsButton.tap()

        let cardPickerRow = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", cardMarker)
        ).firstMatch
        XCTAssertTrue(cardPickerRow.waitForExistence(timeout: launchTimeout), application.debugDescription)
        cardPickerRow.tap()
        localizedButton(["Done", "Готово"], in: application).tap()

        let collectionCard = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", cardMarker)
        ).firstMatch
        XCTAssertTrue(collectionCard.waitForExistence(timeout: launchTimeout), application.debugDescription)
        collectionCard.tap()

        let detailText = application.staticTexts["news.destination.body"]
        XCTAssertTrue(detailText.waitForExistence(timeout: launchTimeout), application.debugDescription)
        XCTAssertTrue(detailText.label.contains(cardMarker), application.debugDescription)
        XCTAssertGreaterThan(detailText.frame.height, 150, application.debugDescription)

        let detailScrollView = application.scrollViews.firstMatch
        for _ in 0..<8 {
            detailScrollView.swipeUp()
        }
        let bottomTabBar = application.staticTexts.matching(
            NSPredicate(format: "label == %@", "Bottom tab bar region")
        ).firstMatch
        XCTAssertTrue(bottomTabBar.waitForExistence(timeout: launchTimeout), application.debugDescription)
        XCTAssertTrue(detailText.isHittable, application.debugDescription)
        XCTAssertLessThanOrEqual(detailText.frame.maxY, bottomTabBar.frame.minY, application.debugDescription)
    }

    /// Exercises actual dismissal/reopening without publishing the discarded draft.
    func testDismissedComposerReopensWithEmptyDraft() {
        continueAfterFailure = false
        let application = makeApplication(authenticated: true, environment: ["TCHOP_KB_VIDEO_DRAFT": "1"])
        application.launch()
        defer { application.terminate() }
        XCTAssertTrue(element("news.feed", in: application).waitForExistence(timeout: launchTimeout))
        openComposer(in: application)
        XCTAssertTrue(application.staticTexts["KB video draft.mp4"].waitForExistence(timeout: launchTimeout))
        let textView = application.textViews.matching(identifier: "composer.text.body").firstMatch
        XCTAssertTrue(textView.waitForExistence(timeout: launchTimeout))
        textView.tap()
        textView.typeText("KB discarded draft")
        XCTAssertTrue((textView.value as? String ?? "").contains("KB discarded draft"))
        let cancel = element("composer.cancelButton", in: application)
        XCTAssertTrue(cancel.waitForExistence(timeout: launchTimeout), application.debugDescription)
        cancel.tap()
        XCTAssertTrue(element("composer.screen", in: application).waitForNonExistence(timeout: launchTimeout))
        XCTAssertFalse(application.staticTexts["KB discarded draft"].exists)
        openComposer(in: application)
        XCTAssertTrue(textView.waitForExistence(timeout: launchTimeout))
        XCTAssertEqual(textView.value as? String, "")
        XCTAssertFalse(application.staticTexts["KB video draft.mp4"].exists)
        element("composer.cancelButton", in: application).tap()
        XCTAssertTrue(element("composer.screen", in: application).waitForNonExistence(timeout: launchTimeout))
    }

    /// Verifies the shell-level plus button hides when the feed scrolls away from the top.
    func testFeedScrollHidesAndRestoresFloatingActionButton() {
        let application = makeApplication(authenticated: true)

        application.launch()

        XCTAssertTrue(element("news.feed", in: application).waitForExistence(timeout: launchTimeout))

        for index in 1...6 {
            publishTextCard("P0 scroll card \(index)", in: application)
        }

        let floatingActionButton = element("shell.fab.create", in: application)
        XCTAssertTrue(floatingActionButton.waitForExistence(timeout: launchTimeout))

        element("news.feed", in: application).swipeUp()
        XCTAssertTrue(floatingActionButton.waitForNonExistence(timeout: launchTimeout))

        element("news.feed", in: application).swipeDown()
        XCTAssertTrue(floatingActionButton.waitForExistence(timeout: launchTimeout))
    }

    /// Verifies launch-time deep links can bring an authenticated session directly to the profile tab.
    func testAuthenticatedLaunchWithInitialProfileDeepLinkShowsProfileRoot() {
        let application = makeApplication(
            authenticated: true,
            initialURL: "tchop://profile"
        )

        application.launch()

        XCTAssertTrue(element("profile.root", in: application).waitForExistence(timeout: launchTimeout))
        XCTAssertTrue(element("ui-smoke", in: application).waitForExistence(timeout: launchTimeout))
    }

    /// Verifies the ReqRes-backed registration flow can be exercised end-to-end from the login UI.
    func testReqResRegistrationFlowShowsShellScreen() {
        let application = makeApplication(
            authenticated: false,
            environment: [
                "TCHOP_API_ENV": "reqres_demo_auth",
                "TCHOP_NETWORK_LOGGING": "1"
            ]
        )

        application.launch()

        XCTAssertTrue(element("login.screen", in: application).waitForExistence(timeout: launchTimeout))

        let emailField = element("login.emailField", in: application)
        XCTAssertTrue(emailField.waitForExistence(timeout: launchTimeout))
        emailField.tap()
        emailField.typeText(reqResEmail)

        let passwordVisibilityButton = element("login.passwordVisibilityButton", in: application)
        XCTAssertTrue(passwordVisibilityButton.waitForExistence(timeout: launchTimeout))
        passwordVisibilityButton.tap()
        XCTAssertEqual(passwordVisibilityButton.label, "Hide password")

        let passwordField = application.textFields.matching(identifier: "login.passwordField").firstMatch
        XCTAssertTrue(passwordField.waitForExistence(timeout: launchTimeout))
        passwordField.tap()
        passwordField.typeText(reqResPassword)
        XCTAssertEqual(passwordField.value as? String, reqResPassword)

        let registerButton = element("login.reqresRegisterButton", in: application)
        XCTAssertTrue(registerButton.waitForExistence(timeout: launchTimeout))
        registerButton.tap()

        XCTAssertTrue(element("shell.screen", in: application).waitForExistence(timeout: 20))
    }

    /// Verifies a deterministic host can invoke Tchop Share and expose its bounded accessibility tree.
    func testShareHostFixtureActivatesTchopShareExtension() throws {
        try XCTSkipUnless(
            ProcessInfo.processInfo.environment["TCHOP_SHARE_HOST_FIXTURE"] == "1",
            "Run the bounded host fixture build/install flow before enabling this test."
        )

        let host = XCUIApplication(bundleIdentifier: "com.example.TchopShareHostFixture")
        host.launch()

        let presentShareButton = host.buttons["shareHost.presentShare"].firstMatch
        XCTAssertTrue(presentShareButton.waitForExistence(timeout: launchTimeout))
        presentShareButton.tap()

        // UIKit exposes activity providers in the host hierarchy as cells. On the
        // restored iOS runtime, third-party providers are behind the More cell.
        if shareExtensionActivity(in: host, timeout: launchTimeout / 3) == nil {
            let moreAction = host.cells["More"].firstMatch
            guard moreAction.waitForExistence(timeout: launchTimeout) else {
                XCTFail("The system activity sheet did not expose More")
                return
            }
            moreAction.tap()
        }

        guard let tchopShareAction = shareExtensionActivity(in: host, timeout: launchTimeout) else {
            XCTFail("Tchop Share was not exposed by the system activity sheet")
            return
        }
        tchopShareAction.tap()

        let shareExtension = XCUIApplication(bundleIdentifier: "com.example.TchopApp.share")
        let shareScreen = shareExtension.descendants(matching: .any)
            .matching(identifier: "shareExtension.screen")
            .firstMatch
        XCTAssertTrue(shareScreen.waitForExistence(timeout: launchTimeout))

        let closeButton = shareExtension.descendants(matching: .any)
            .matching(identifier: "shareExtension.closeButton")
            .firstMatch
        XCTAssertTrue(closeButton.waitForExistence(timeout: launchTimeout))
        XCTAssertFalse(closeButton.label.isEmpty)
        XCTAssertTrue(closeButton.isHittable)
        closeButton.tap()
    }

    /// Resolves the provider label exposed by the system activity sheet.
    ///
    /// iOS may render a Share extension using the containing app's display name
    /// (`TchopApp`) instead of the extension's own display name (`Tchop Share`).
    /// The post-selection bundle identifier remains the authoritative contract.
    private func shareExtensionActivity(
        in host: XCUIApplication,
        timeout: TimeInterval
    ) -> XCUIElement? {
        for label in ["Tchop Share", "TchopApp"] {
            let cell = host.cells[label].firstMatch
            if cell.waitForExistence(timeout: timeout) {
                return cell
            }

            let button = host.buttons[label].firstMatch
            if button.waitForExistence(timeout: timeout) {
                return button
            }
        }

        return nil
    }

    /// Creates a configured application instance for UI smoke coverage.
    private func makeApplication(
        authenticated: Bool,
        initialURL: String? = nil,
        environment: [String: String] = [:],
        localeIdentifier: String? = nil,
        contentSizeCategory: String? = nil
    ) -> XCUIApplication {
        let application = XCUIApplication()
        application.launchEnvironment["TCHOP_UI_TEST_MODE"] = "1"
        application.launchEnvironment["TCHOP_UI_TEST_USERNAME"] = "ui-smoke"
        environment.forEach { key, value in
            application.launchEnvironment[key] = value
        }

        if authenticated {
            application.launchEnvironment["TCHOP_UI_TEST_AUTHENTICATED"] = "1"
        }

        if let initialURL {
            application.launchEnvironment["TCHOP_UI_TEST_INITIAL_URL"] = initialURL
        }

        if let localeIdentifier {
            let languageCode = localeIdentifier
                .split(whereSeparator: { $0 == "_" || $0 == "-" })
                .first
                .map { String($0) } ?? localeIdentifier
            application.launchArguments += [
                "-AppleLanguages",
                "(\(languageCode))",
                "-AppleLocale",
                localeIdentifier
            ]
        }

        if let contentSizeCategory {
            application.launchArguments += [
                "-UIPreferredContentSizeCategoryName",
                contentSizeCategory
            ]
        }

        return application
    }

    private func exerciseMixesJourney(in application: XCUIApplication, russian: Bool) {
        let cardMarker = "Mixes journey card"
        let finalDetailLine = "Final Mixes detail line."
        let cardText = "\(cardMarker)\n" + String(repeating: "line\n", count: 31) + finalDetailLine
        let mixTitle = "Mixes Acceptance"
        let renamedTitle = "Renamed Mix"
        let tabLabel = russian ? "Подборки" : "Mixes"
        let noMixesTitle = russian ? "Подборок пока нет" : "No mixes yet"
        let renameLabel = russian ? "Переименовать" : "Rename"
        let deleteLabel = russian ? "Удалить" : "Delete"
        let deleteConfirmationLabel = russian ? "Удалить подборку" : "Delete mix"
        let removePrefix = russian ? "Убрать" : "Remove"

        XCTAssertTrue(element("news.feed", in: application).waitForExistence(timeout: launchTimeout))
        publishTextCard(cardText, in: application)

        localizedButton([tabLabel], in: application).tap()
        XCTAssertTrue(element("mixes.root", in: application).waitForExistence(timeout: launchTimeout))
        XCTAssertTrue(application.staticTexts[noMixesTitle].waitForExistence(timeout: launchTimeout))
        element("mixes.state.action", in: application).tap()

        let titleField = element("mixes.title.field", in: application)
        XCTAssertTrue(titleField.waitForExistence(timeout: launchTimeout))
        titleField.tap()
        titleField.typeText(mixTitle)
        element("mixes.title.save", in: application).tap()
        XCTAssertTrue(element("mixes.collection.empty", in: application).waitForExistence(timeout: launchTimeout))

        element("mixes.collection.addCards", in: application).tap()
        let cardPickerRow = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", cardMarker)
        ).firstMatch
        XCTAssertTrue(cardPickerRow.waitForExistence(timeout: launchTimeout), application.debugDescription)
        cardPickerRow.tap()
        localizedButton(["Done", "Готово"], in: application).tap()

        application.navigationBars.buttons.firstMatch.tap()
        let collectionRow = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", mixTitle)
        ).firstMatch
        XCTAssertTrue(collectionRow.waitForExistence(timeout: launchTimeout), application.debugDescription)
        let cardCount = element("mixes.collection.cardCount", in: application)
        XCTAssertTrue(cardCount.waitForExistence(timeout: launchTimeout), application.debugDescription)
        XCTAssertEqual(cardCount.label, russian ? "1 карточка" : "1 card", application.debugDescription)
        collectionRow.tap()

        let collectionCard = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", cardMarker)
        ).firstMatch
        XCTAssertTrue(collectionCard.waitForExistence(timeout: launchTimeout))
        collectionCard.tap()
        let finalDetailText = application.staticTexts["news.destination.body"]
        XCTAssertTrue(finalDetailText.waitForExistence(timeout: launchTimeout), application.debugDescription)
        let detailScrollView = application.scrollViews.firstMatch
        XCTAssertTrue(detailScrollView.waitForExistence(timeout: launchTimeout))
        for _ in 0..<8 {
            detailScrollView.swipeUp()
        }
        let bottomTabBar = application.staticTexts.matching(
            NSPredicate(format: "label == %@", "Bottom tab bar region")
        )
            .firstMatch
        XCTAssertTrue(bottomTabBar.exists, application.debugDescription)
        XCTAssertTrue(finalDetailText.label.contains(finalDetailLine), application.debugDescription)
        XCTAssertTrue(finalDetailText.isHittable, application.debugDescription)
        XCTAssertLessThanOrEqual(
            finalDetailText.frame.maxY,
            bottomTabBar.frame.minY,
            application.debugDescription
        )
        application.navigationBars.buttons.firstMatch.tap()

        let removeCardButton = application.buttons.matching(
            NSPredicate(format: "label BEGINSWITH %@ AND label CONTAINS %@", removePrefix, cardMarker)
        ).firstMatch
        XCTAssertTrue(removeCardButton.waitForExistence(timeout: launchTimeout), application.debugDescription)
        removeCardButton.tap()
        XCTAssertTrue(element("mixes.collection.empty", in: application).waitForExistence(timeout: launchTimeout))

        element("mixes.collection.addCards", in: application).tap()
        let repopulatedCardPickerRow = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", cardMarker)
        ).firstMatch
        XCTAssertTrue(repopulatedCardPickerRow.waitForExistence(timeout: launchTimeout), application.debugDescription)
        repopulatedCardPickerRow.tap()
        localizedButton(["Done", "Готово"], in: application).tap()
        let repopulatedCollectionCard = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", cardMarker)
        ).firstMatch
        XCTAssertTrue(repopulatedCollectionCard.waitForExistence(timeout: launchTimeout), application.debugDescription)

        let actionsButton = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", mixTitle)
        ).firstMatch
        XCTAssertTrue(actionsButton.waitForExistence(timeout: launchTimeout), application.debugDescription)
        actionsButton.tap()
        localizedButton([renameLabel], in: application).tap()

        XCTAssertTrue(titleField.waitForExistence(timeout: launchTimeout))
        titleField.tap()
        titleField.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: mixTitle.count))
        titleField.typeText(renamedTitle)
        element("mixes.title.save", in: application).tap()
        XCTAssertTrue(application.navigationBars[renamedTitle].waitForExistence(timeout: launchTimeout))

        let renamedActionsButton = application.buttons.matching(
            NSPredicate(format: "label CONTAINS %@", renamedTitle)
        ).firstMatch
        XCTAssertTrue(renamedActionsButton.waitForExistence(timeout: launchTimeout))
        renamedActionsButton.tap()
        localizedButton([deleteLabel], in: application).tap()
        localizedButton([deleteConfirmationLabel], in: application).tap()

        XCTAssertTrue(element("mixes.empty", in: application).waitForExistence(timeout: launchTimeout))
        localizedButton(["News", "Новости"], in: application).tap()
        let retainedFeedCard = application.staticTexts.matching(
            NSPredicate(format: "label CONTAINS %@", cardMarker)
        ).firstMatch
        XCTAssertTrue(retainedFeedCard.waitForExistence(timeout: launchTimeout), application.debugDescription)
    }

    /// Publishes a plain text feed card through the real app composer UI.
    private func publishTextCard(_ text: String, in application: XCUIApplication) {
        openComposer(in: application)

        let textView = application.textViews.matching(identifier: "composer.text.body").firstMatch
        XCTAssertTrue(textView.waitForExistence(timeout: launchTimeout))
        textView.tap()
        textView.typeText(text)
        application.swipeDown()

        let publishButton = element("composer.publishButton", in: application)
        XCTAssertTrue(publishButton.waitForExistence(timeout: launchTimeout))
        publishButton.tap()

        XCTAssertTrue(element("composer.screen", in: application).waitForNonExistence(timeout: launchTimeout))
    }

    private func openComposer(in application: XCUIApplication) {
        let floatingActionButton = element("shell.fab.create", in: application)
        XCTAssertTrue(floatingActionButton.waitForExistence(timeout: launchTimeout))
        floatingActionButton.tap()

        let newPostButton = application.buttons["New post"].firstMatch.exists
            ? application.buttons["New post"].firstMatch
            : application.buttons["Новый пост"].firstMatch
        XCTAssertTrue(newPostButton.waitForExistence(timeout: launchTimeout))
        newPostButton.tap()

        XCTAssertTrue(element("composer.screen", in: application).waitForExistence(timeout: launchTimeout))

    }

    private func localizedButton(_ labels: [String], in application: XCUIApplication) -> XCUIElement {
        application.buttons.matching(NSPredicate(format: "label IN %@", labels)).firstMatch
    }

    /// Resolves a UI element by accessibility identifier without assuming its element type.
    private func element(_ identifier: String, in application: XCUIApplication) -> XCUIElement {
        let identifiedElement = application.descendants(matching: .any).matching(identifier: identifier).firstMatch
        if identifiedElement.exists {
            return identifiedElement
        }

        switch identifier {
        case "shell.fab.create":
            // iOS 26 Liquid Glass currently exposes the FAB by accessibility label in UI tests,
            // while the visual SwiftUI button keeps the stable identifier for platforms that surface it.
            let englishCreateButton = application.buttons["Create"].firstMatch
            if englishCreateButton.exists {
                return englishCreateButton
            }
            return application.buttons["Создать"].firstMatch

        case "composer.cancelButton":
            return application.buttons.matching(NSPredicate(format: "label IN %@", ["Cancel", "Отмена"])).firstMatch

        case "composer.publishButton":
            let publishButton = application.buttons["Publish"].firstMatch
            if publishButton.exists {
                return publishButton
            }
            return application.buttons["Опубликовать"].firstMatch

        default:
            return identifiedElement
        }
    }
}
