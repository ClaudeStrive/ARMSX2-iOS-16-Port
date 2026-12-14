// AppState.swift — App screen state management
// SPDX-License-Identifier: GPL-3.0+

import SwiftUI
import UIKit

@MainActor
final class AppState: ObservationShimObject {
    static let shared = AppState()
    nonisolated static let systemChromeNeedsUpdateNotification = Notification.Name("ARMSX2iOSSystemChromeNeedsUpdate")
    static let releaseMenuBackgroundResourcesNotification = Notification.Name("ARMSX2iOSReleaseMenuBackgroundResources")

    enum Screen {
        case menu
        case playing
    }

    @Tracked var currentScreen: Screen = .menu {
        didSet {
            if systemChromeNotificationsEnabled, oldValue != currentScreen {
                NotificationCenter.default.post(name: Self.systemChromeNeedsUpdateNotification, object: nil)
            }
        }
    }
    @Tracked var pendingLibraryExport: String?
    @Tracked var externalDisplayConnected = false
    @Tracked var sizeTransitions = 0
    // Written by the hinge interaction on the menu hosting view.
    @Tracked var hingePartiallyOpen = false
    @Tracked var hingePresent = false
    @Tracked var hideStatusBar: Bool = false {
        didSet {
            if systemChromeNotificationsEnabled, oldValue != hideStatusBar {
                NotificationCenter.default.post(name: Self.systemChromeNeedsUpdateNotification, object: nil)
            }
        }
    }
    @Tracked var hideHomeIndicator: Bool = false {
        didSet {
            if systemChromeNotificationsEnabled, oldValue != hideHomeIndicator {
                NotificationCenter.default.post(name: Self.systemChromeNeedsUpdateNotification, object: nil)
            }
        }
    }

    private var systemChromeNotificationsEnabled = false

    private init() {
        let automaticGameStartup = SettingsStore._automaticLoadLastGameConfig.load()
        // Seed the intro status bar before UIKit first asks for it, not in onAppear.
        // Automatic game startup skips the intro and leaves the bar to GameScreenView.
        if !automaticGameStartup {
            hideStatusBar = UserDefaults.standard.object(
                forKey: "ARMSX2iOSHideIntroStatusBar"
            ) as? Bool ?? true
        }
        systemChromeNotificationsEnabled = true
    }

    func restoreMenuSystemChrome() {
        // SDL's root controller owns gameplay fullscreen, so clear it before the menu chrome.
        ARMSX2Bridge.setFullScreen(false)
        hideStatusBar = false
        hideHomeIndicator = false
    }
}
