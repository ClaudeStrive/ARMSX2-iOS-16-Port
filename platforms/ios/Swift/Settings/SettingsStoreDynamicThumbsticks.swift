// SettingsStoreDynamicThumbsticks.swift — virtual-pad gesture settings, SettingsStore.DynamicThumbsticks
// SPDX-License-Identifier: GPL-3.0+

import Foundation

extension SettingsStore {
    @MainActor
    final class DynamicThumbsticks: ObservationShimObject {
        private static let section = "ARMSX2iOS/DynamicThumbsticks"

        @Tracked var legacyThumbsticks: Bool { didSet { setBool("LegacyThumbsticks", legacyThumbsticks) } }
        @Tracked var dynamicThumbsticks: Bool { didSet { setBool("DynamicThumbsticks", dynamicThumbsticks) } }
        @Tracked var swipeCamera: Bool { didSet { setBool("SwipeCamera", swipeCamera) } }
        @Tracked var gyroscopeCamera: Bool { didSet { setBool("GyroscopeCamera", gyroscopeCamera) } }

        @Tracked var movementSensitivity: Double { didSet { setDouble("MovementSensitivity", movementSensitivity) } }
        @Tracked var lookSensitivity: Double { didSet { setDouble("LookSensitivity", lookSensitivity) } }
        @Tracked var swipeSensitivity: Double { didSet { setDouble("SwipeSensitivity", swipeSensitivity) } }
        @Tracked var swipeHorizontalSensitivity: Double {
            didSet { setDouble("SwipeHorizontalSensitivity", swipeHorizontalSensitivity) }
        }
        @Tracked var swipeVerticalSensitivity: Double {
            didSet { setDouble("SwipeVerticalSensitivity", swipeVerticalSensitivity) }
        }
        @Tracked var swipeSensitivityWhileAimingEnabled: Bool {
            didSet { setBool("SwipeSensitivityWhileAimingEnabled", swipeSensitivityWhileAimingEnabled) }
        }
        @Tracked var swipeSensitivityWhileAiming: Double {
            didSet { setDouble("SwipeSensitivityWhileAiming", swipeSensitivityWhileAiming) }
        }
        @Tracked var swipeHorizontalSensitivityWhileAiming: Double {
            didSet { setDouble("SwipeHorizontalSensitivityWhileAiming", swipeHorizontalSensitivityWhileAiming) }
        }
        @Tracked var swipeVerticalSensitivityWhileAiming: Double {
            didSet { setDouble("SwipeVerticalSensitivityWhileAiming", swipeVerticalSensitivityWhileAiming) }
        }
        @Tracked var swipeSensitivityWhileNotAimingEnabled: Bool {
            didSet { setBool("SwipeSensitivityWhileNotAimingEnabled", swipeSensitivityWhileNotAimingEnabled) }
        }
        @Tracked var swipeSensitivityWhileNotAiming: Double {
            didSet { setDouble("SwipeSensitivityWhileNotAiming", swipeSensitivityWhileNotAiming) }
        }
        @Tracked var swipeHorizontalSensitivityWhileNotAiming: Double {
            didSet { setDouble("SwipeHorizontalSensitivityWhileNotAiming", swipeHorizontalSensitivityWhileNotAiming) }
        }
        @Tracked var swipeVerticalSensitivityWhileNotAiming: Double {
            didSet { setDouble("SwipeVerticalSensitivityWhileNotAiming", swipeVerticalSensitivityWhileNotAiming) }
        }
        @Tracked var gyroSensitivity: Double { didSet { setDouble("GyroSensitivity", gyroSensitivity) } }
        @Tracked var gyroAcceleration: Double { didSet { setDouble("GyroAcceleration", gyroAcceleration) } }
        @Tracked var gyroSmoothing: Double { didSet { setDouble("GyroSmoothing", gyroSmoothing) } }
        @Tracked var gyroDeadZone: Double { didSet { setDouble("GyroDeadZone", gyroDeadZone) } }
        @Tracked var gyroMaximumRate: Double { didSet { setDouble("GyroMaximumRate", gyroMaximumRate) } }
        @Tracked var invertGyroHorizontal: Bool { didSet { setBool("InvertGyroHorizontal", invertGyroHorizontal) } }
        @Tracked var invertGyroVertical: Bool { didSet { setBool("InvertGyroVertical", invertGyroVertical) } }

        @Tracked var thumbstickRadius: Double { didSet { setDouble("ThumbstickRadius", thumbstickRadius) } }
        @Tracked var leftThumbstickAreaScale: Double {
            didSet { setDouble("LeftThumbstickAreaScale", leftThumbstickAreaScale) }
        }
        @Tracked var rightThumbstickAreaScale: Double {
            didSet { setDouble("RightThumbstickAreaScale", rightThumbstickAreaScale) }
        }
        @Tracked var deadZone: Double { didSet { setDouble("DeadZone", deadZone) } }
        @Tracked var leftInstantDeadzoneEnabled: Bool {
            didSet { setBool("LeftInstantDeadzoneEnabled", leftInstantDeadzoneEnabled) }
        }
        @Tracked var leftNegativeDeadzone: Double {
            didSet { setDouble("LeftNegativeDeadzone", leftNegativeDeadzone) }
        }
        @Tracked var rightInstantDeadzoneEnabled: Bool {
            didSet { setBool("RightInstantDeadzoneEnabled", rightInstantDeadzoneEnabled) }
        }
        @Tracked var rightNegativeDeadzone: Double {
            didSet { setDouble("RightNegativeDeadzone", rightNegativeDeadzone) }
        }
        @Tracked var convertSwipeToDynamicJoystick: Bool {
            didSet { setBool("ConvertSwipeToDynamicJoystick", convertSwipeToDynamicJoystick) }
        }
        @Tracked var convertIntoDynamicThumbstickThreshold: Double {
            didSet {
                setDouble(
                    "ConvertIntoDynamicThumbstickThreshold",
                    convertIntoDynamicThumbstickThreshold
                )
            }
        }
        @Tracked var pullingBackDistance: Double {
            didSet { setDouble("PullingBackDistance", pullingBackDistance) }
        }
        @Tracked var thumbstickOpacity: Double { didSet { setDouble("ThumbstickOpacity", thumbstickOpacity) } }
        @Tracked var baseOpacity: Double { didSet { setDouble("BaseOpacity", baseOpacity) } }
        @Tracked var trailOpacity: Double { didSet { setDouble("TrailOpacity", trailOpacity) } }
        @Tracked var activationHaptics: Bool { didSet { setBool("ActivationHaptics", activationHaptics) } }

        @Tracked var leftThumbstickActionsEnabled: Bool { didSet { setBool("LeftThumbstickActionsEnabled", leftThumbstickActionsEnabled) } }
        @Tracked var rightThumbstickActionsEnabled: Bool { didSet { setBool("DynamicThumbstickActionsEnabled", rightThumbstickActionsEnabled) } }
        @Tracked var holdAimWhileSwipe: Bool { didSet { setBool("HoldAimWhileSwipe", holdAimWhileSwipe) } }
        @Tracked var doubleTapToHoldAim: Bool { didSet { setBool("DoubleTapToHoldAim", doubleTapToHoldAim) } }
        @Tracked var singleTapActionOnNonAimMode: Bool {
            didSet { setBool("SingleTapActionOnNonAimMode", singleTapActionOnNonAimMode) }
        }
        @Tracked var actionsOnNonAimMode: Bool { didSet { setBool("ActionsOnNonAimMode", actionsOnNonAimMode) } }
        @Tracked var tapToFire: Bool { didSet { setBool("TapToFire", tapToFire) } }
        @Tracked var rapidTapFireEnabled: Bool { didSet { setBool("RapidTapFireEnabled", rapidTapFireEnabled) } }
        @Tracked var releaseFireWhenTouchEnds: Bool { didSet { setBool("ReleaseFireWhenTouchEnds", releaseFireWhenTouchEnds) } }
        @Tracked var extendFireWhileDragging: Bool { didSet { setBool("ExtendFireWhileDragging", extendFireWhileDragging) } }
        @Tracked var aimReleaseDelay: Double { didSet { setDouble("AimReleaseDelay", aimReleaseDelay) } }
        @Tracked var doubleTapWindow: Double { didSet { setDouble("DoubleTapWindow", doubleTapWindow) } }
        @Tracked var tapMaximumDuration: Double { didSet { setDouble("TapMaximumDuration", tapMaximumDuration) } }
        @Tracked var tapTravelTolerance: Double { didSet { setDouble("TapTravelTolerance", tapTravelTolerance) } }
        @Tracked var rapidTapWindow: Double { didSet { setDouble("RapidTapWindow", rapidTapWindow) } }
        @Tracked var rapidTapActivationCount: Int { didSet { setInt("RapidTapActivationCount", rapidTapActivationCount) } }
        @Tracked var fireReleaseDelay: Double { didSet { setDouble("FireReleaseDelay", fireReleaseDelay) } }
        @Tracked var automaticFireInterval: Double { didSet { setDouble("AutomaticFireInterval", automaticFireInterval) } }
        @Tracked var dynamicCrosshairEnabled: Bool { didSet { setBool("DynamicCrosshairEnabled", dynamicCrosshairEnabled) } }
        @Tracked var showCrosshairWhileHoldingSwipe: Bool {
            didSet { setBool("ShowCrosshairWhileHoldingSwipe", showCrosshairWhileHoldingSwipe) }
        }
        @Tracked var swipeCrosshairHideDelay: Double {
            didSet { setDouble("SwipeCrosshairHideDelay", swipeCrosshairHideDelay) }
        }
        @Tracked var triggerButtonWhenUnholdingSwipe: Int {
            didSet { setInt("TriggerButtonWhenUnholdingSwipe", triggerButtonWhenUnholdingSwipe) }
        }
        @Tracked var dynamicCrosshairSize: Double { didSet { setDouble("DynamicCrosshairSize", dynamicCrosshairSize) } }
        @Tracked var dynamicCrosshairOpacity: Double {
            didSet { setDouble("DynamicCrosshairOpacity", dynamicCrosshairOpacity) }
        }
        @Tracked var dynamicCrosshairType: DynamicCrosshairType {
            didSet { setInt("DynamicCrosshairType", dynamicCrosshairType.rawValue) }
        }
        @Tracked var dynamicCrosshairAnimation: DynamicCrosshairAnimation {
            didSet { setInt("DynamicCrosshairAnimation", dynamicCrosshairAnimation.rawValue) }
        }
        @Tracked var leftAimButton: VirtualPadActionButton { didSet { setInt("LeftAimButton", leftAimButton.rawValue) } }
        @Tracked var leftFireButton: VirtualPadActionButton { didSet { setInt("LeftFireButton", leftFireButton.rawValue) } }
        @Tracked var leftHoldFireButton: VirtualPadActionButton { didSet { setInt("LeftHoldFireButton", leftHoldFireButton.rawValue) } }
        @Tracked var rightAimButton: VirtualPadActionButton { didSet { setInt("AimButton", rightAimButton.rawValue) } }
        @Tracked var rightFireButton: VirtualPadActionButton { didSet { setInt("FireButton", rightFireButton.rawValue) } }
        @Tracked var rightHoldFireButton: VirtualPadActionButton { didSet { setInt("HoldFireButton", rightHoldFireButton.rawValue) } }

        init() {
            legacyThumbsticks = Self.bool("LegacyThumbsticks", default: true)
            dynamicThumbsticks = Self.bool("DynamicThumbsticks", default: false)
            swipeCamera = Self.bool("SwipeCamera", default: false)
            gyroscopeCamera = Self.bool("GyroscopeCamera", default: false)
            movementSensitivity = Self.double("MovementSensitivity", default: 1.0)
            lookSensitivity = Self.double("LookSensitivity", default: 1.0)
            let storedSwipeSensitivity = Self.double("SwipeSensitivity", default: 0.28)
            swipeSensitivity = storedSwipeSensitivity
            swipeHorizontalSensitivity = Self.double("SwipeHorizontalSensitivity", default: 1)
            swipeVerticalSensitivity = Self.double("SwipeVerticalSensitivity", default: 1)
            swipeSensitivityWhileAimingEnabled = Self.bool("SwipeSensitivityWhileAimingEnabled", default: true)
            swipeSensitivityWhileAiming = Self.double("SwipeSensitivityWhileAiming", default: 0.28)
            swipeHorizontalSensitivityWhileAiming = Self.double("SwipeHorizontalSensitivityWhileAiming", default: 1)
            swipeVerticalSensitivityWhileAiming = Self.double("SwipeVerticalSensitivityWhileAiming", default: 1)
            swipeSensitivityWhileNotAimingEnabled = Self.bool("SwipeSensitivityWhileNotAimingEnabled", default: true)
            swipeSensitivityWhileNotAiming = Self.double("SwipeSensitivityWhileNotAiming", default: 0.46)
            swipeHorizontalSensitivityWhileNotAiming = Self.double("SwipeHorizontalSensitivityWhileNotAiming", default: 1)
            swipeVerticalSensitivityWhileNotAiming = Self.double("SwipeVerticalSensitivityWhileNotAiming", default: 1)
            gyroSensitivity = Self.double("GyroSensitivity", default: 1.5)
            gyroAcceleration = Self.double("GyroAcceleration", default: 0.35)
            gyroSmoothing = Self.double("GyroSmoothing", default: 0.72)
            gyroDeadZone = Self.double("GyroDeadZone", default: 0.03)
            gyroMaximumRate = Self.double("GyroMaximumRate", default: 6.0)
            invertGyroHorizontal = Self.bool("InvertGyroHorizontal", default: false)
            invertGyroVertical = Self.bool("InvertGyroVertical", default: false)
            thumbstickRadius = Self.double("ThumbstickRadius", default: 52)
            leftThumbstickAreaScale = Self.double("LeftThumbstickAreaScale", default: 3)
            rightThumbstickAreaScale = Self.double("RightThumbstickAreaScale", default: 3)
            deadZone = Self.double("DeadZone", default: 0.08)
            leftInstantDeadzoneEnabled = Self.bool("LeftInstantDeadzoneEnabled", default: false)
            leftNegativeDeadzone = Self.double("LeftNegativeDeadzone", default: -0.08)
            rightInstantDeadzoneEnabled = Self.bool("RightInstantDeadzoneEnabled", default: false)
            rightNegativeDeadzone = Self.double("RightNegativeDeadzone", default: -0.08)
            convertSwipeToDynamicJoystick = Self.bool("ConvertSwipeToDynamicJoystick", default: false)
            convertIntoDynamicThumbstickThreshold = Self.double(
                "ConvertIntoDynamicThumbstickThreshold",
                default: 1
            )
            pullingBackDistance = Self.double(
                "PullingBackDistance",
                default: 0.05
            )
            thumbstickOpacity = Self.double("ThumbstickOpacity", default: 0.72)
            baseOpacity = Self.double("BaseOpacity", default: 0.20)
            trailOpacity = Self.double("TrailOpacity", default: 0.10)
            activationHaptics = Self.bool("ActivationHaptics", default: true)
            leftThumbstickActionsEnabled = Self.bool("LeftThumbstickActionsEnabled", default: false)
            rightThumbstickActionsEnabled = Self.bool("DynamicThumbstickActionsEnabled", default: false)
            holdAimWhileSwipe = Self.bool("HoldAimWhileSwipe", default: false)
            doubleTapToHoldAim = Self.bool("DoubleTapToHoldAim", default: false)
            singleTapActionOnNonAimMode = Self.bool("SingleTapActionOnNonAimMode", default: true)
            actionsOnNonAimMode = Self.bool("ActionsOnNonAimMode", default: false)
            tapToFire = Self.bool("TapToFire", default: true)
            rapidTapFireEnabled = Self.bool("RapidTapFireEnabled", default: true)
            releaseFireWhenTouchEnds = Self.bool("ReleaseFireWhenTouchEnds", default: true)
            extendFireWhileDragging = Self.bool("ExtendFireWhileDragging", default: true)
            aimReleaseDelay = Self.double("AimReleaseDelay", default: 1.25)
            doubleTapWindow = Self.double("DoubleTapWindow", default: 0.28)
            tapMaximumDuration = Self.double("TapMaximumDuration", default: 0.18)
            tapTravelTolerance = Self.double("TapTravelTolerance", default: 12)
            rapidTapWindow = Self.double("RapidTapWindow", default: 0.28)
            rapidTapActivationCount = Self.int("RapidTapActivationCount", default: 2)
            fireReleaseDelay = Self.double("FireReleaseDelay", default: 0)
            automaticFireInterval = Self.double("AutomaticFireInterval", default: 0.12)
            dynamicCrosshairEnabled = Self.bool("DynamicCrosshairEnabled", default: false)
            showCrosshairWhileHoldingSwipe = Self.bool("ShowCrosshairWhileHoldingSwipe", default: false)
            swipeCrosshairHideDelay = Self.double("SwipeCrosshairHideDelay", default: 0.5)
            triggerButtonWhenUnholdingSwipe = Self.int("TriggerButtonWhenUnholdingSwipe", default: -1)
            dynamicCrosshairSize = Self.double("DynamicCrosshairSize", default: 32)
            dynamicCrosshairOpacity = Self.double("DynamicCrosshairOpacity", default: 0.70)
            dynamicCrosshairType = DynamicCrosshairType(
                rawValue: Self.int("DynamicCrosshairType", default: DynamicCrosshairType.fourBoxes.rawValue)
            ) ?? .fourBoxes
            dynamicCrosshairAnimation = DynamicCrosshairAnimation(
                rawValue: Self.int("DynamicCrosshairAnimation", default: DynamicCrosshairAnimation.reactive.rawValue)
            ) ?? .reactive
            leftAimButton = Self.actionButton("LeftAimButton", default: .rightShoulder)
            leftFireButton = Self.actionButton("LeftFireButton", default: .faceLeft)
            leftHoldFireButton = Self.actionButton("LeftHoldFireButton", default: .faceLeft)
            rightAimButton = Self.actionButton("AimButton", default: .rightShoulder)
            rightFireButton = Self.actionButton("FireButton", default: .faceLeft)
            rightHoldFireButton = Self.actionButton("HoldFireButton", default: .faceLeft)

            if legacyThumbsticks == dynamicThumbsticks {
                legacyThumbsticks = true
                dynamicThumbsticks = false
            }
            if actionsOnNonAimMode && doubleTapToHoldAim {
                doubleTapToHoldAim = false
                setBool("DoubleTapToHoldAim", false)
            } else if holdAimWhileSwipe && doubleTapToHoldAim {
                doubleTapToHoldAim = false
                setBool("DoubleTapToHoldAim", false)
            }
        }

        func setLegacyThumbsticks(_ enabled: Bool) {
            if enabled {
                dynamicThumbsticks = false
                legacyThumbsticks = true
            } else {
                legacyThumbsticks = false
                dynamicThumbsticks = true
            }
        }

        func setDynamicThumbsticks(_ enabled: Bool) {
            if enabled {
                legacyThumbsticks = false
                dynamicThumbsticks = true
            } else {
                dynamicThumbsticks = false
                legacyThumbsticks = true
            }
        }

        func setHoldAimWhileSwipe(_ enabled: Bool) {
            holdAimWhileSwipe = enabled
            if enabled {
                doubleTapToHoldAim = false
            }
        }

        func setDoubleTapToHoldAim(_ enabled: Bool) {
            doubleTapToHoldAim = enabled
            if enabled {
                holdAimWhileSwipe = false
                actionsOnNonAimMode = false
            }
        }

        func setActionsOnNonAimMode(_ enabled: Bool) {
            actionsOnNonAimMode = enabled
            if enabled {
                doubleTapToHoldAim = false
            }
        }

        var singleTapActionAllowedInNonAimMode: Bool {
            !doubleTapToHoldAim || singleTapActionOnNonAimMode || actionsOnNonAimMode
        }

        func setConvertIntoDynamicThumbstickThreshold(_ value: Double) {
            convertIntoDynamicThumbstickThreshold = min(max(value, 0.01), 3)
        }

        func setPullingBackDistance(_ value: Double) {
            pullingBackDistance = min(max(value, 0.01), 1)
        }

        var effectiveSwipeConversionSettings: (dynamicThumbstick: Double, pullingBack: Double) {
            (
                min(max(convertIntoDynamicThumbstickThreshold, 0.01), 3),
                min(max(pullingBackDistance, 0.01), 1)
            )
        }

        static func automaticFireBlockedByHardcore() -> Bool {
            let state = ARMSX2Bridge.retroAchievementsState()
            let active = (state[.hardcoreActive] as? NSNumber)?.boolValue ?? false
            let preference = (state[.hardcorePreference] as? NSNumber)?.boolValue ?? false
            let achievementsEnabled = (state[.enabled] as? NSNumber)?.boolValue ??
                SettingsStore._achievementsEnabledConfig.load()
            let persistedPreference = SettingsStore._achievementsChallengeModeConfig.load()
            return active || ARMSX2Bridge.isRetroAchievementsHardcoreActive() ||
                (achievementsEnabled && (preference || persistedPreference))
        }

        func restoreDefaults() {
            legacyThumbsticks = true
            dynamicThumbsticks = false
            swipeCamera = false
            gyroscopeCamera = false
            movementSensitivity = 1
            lookSensitivity = 1
            swipeSensitivity = 0.28
            swipeHorizontalSensitivity = 1
            swipeVerticalSensitivity = 1
            swipeSensitivityWhileAimingEnabled = true
            swipeSensitivityWhileAiming = 0.28
            swipeHorizontalSensitivityWhileAiming = 1
            swipeVerticalSensitivityWhileAiming = 1
            swipeSensitivityWhileNotAimingEnabled = true
            swipeSensitivityWhileNotAiming = 0.46
            swipeHorizontalSensitivityWhileNotAiming = 1
            swipeVerticalSensitivityWhileNotAiming = 1
            gyroSensitivity = 1.5
            gyroAcceleration = 0.35
            gyroSmoothing = 0.72
            gyroDeadZone = 0.03
            gyroMaximumRate = 6
            invertGyroHorizontal = false
            invertGyroVertical = false
            thumbstickRadius = 52
            leftThumbstickAreaScale = 3
            rightThumbstickAreaScale = 3
            deadZone = 0.08
            leftInstantDeadzoneEnabled = false
            leftNegativeDeadzone = -0.08
            rightInstantDeadzoneEnabled = false
            rightNegativeDeadzone = -0.08
            convertSwipeToDynamicJoystick = false
            convertIntoDynamicThumbstickThreshold = 1
            pullingBackDistance = 0.05
            thumbstickOpacity = 0.72
            baseOpacity = 0.20
            trailOpacity = 0.10
            activationHaptics = true
            leftThumbstickActionsEnabled = false
            rightThumbstickActionsEnabled = false
            holdAimWhileSwipe = false
            doubleTapToHoldAim = false
            singleTapActionOnNonAimMode = true
            actionsOnNonAimMode = false
            tapToFire = true
            rapidTapFireEnabled = true
            releaseFireWhenTouchEnds = true
            extendFireWhileDragging = true
            aimReleaseDelay = 1.25
            doubleTapWindow = 0.28
            tapMaximumDuration = 0.18
            tapTravelTolerance = 12
            rapidTapWindow = 0.28
            rapidTapActivationCount = 2
            fireReleaseDelay = 0
            automaticFireInterval = 0.12
            dynamicCrosshairEnabled = false
            showCrosshairWhileHoldingSwipe = false
            swipeCrosshairHideDelay = 0.5
            triggerButtonWhenUnholdingSwipe = -1
            dynamicCrosshairSize = 32
            dynamicCrosshairOpacity = 0.70
            dynamicCrosshairType = .fourBoxes
            dynamicCrosshairAnimation = .reactive
            leftAimButton = .rightShoulder
            leftFireButton = .faceLeft
            leftHoldFireButton = .faceLeft
            rightAimButton = .rightShoulder
            rightFireButton = .faceLeft
            rightHoldFireButton = .faceLeft
        }

        func aimButton(for side: VirtualPadThumbstickSide) -> VirtualPadActionButton {
            side == .left ? leftAimButton : rightAimButton
        }

        func fireButton(for side: VirtualPadThumbstickSide) -> VirtualPadActionButton {
            side == .left ? leftFireButton : rightFireButton
        }

        func holdFireButton(for side: VirtualPadThumbstickSide) -> VirtualPadActionButton {
            side == .left ? leftHoldFireButton : rightHoldFireButton
        }

        var swipeReleaseActionButton: VirtualPadActionButton? {
            VirtualPadActionButton(rawValue: triggerButtonWhenUnholdingSwipe)
        }

        func effectiveSwipeSensitivity(isAiming: Bool) -> (horizontal: Double, vertical: Double) {
            if isAiming, swipeSensitivityWhileAimingEnabled {
                return (
                    swipeSensitivityWhileAiming * swipeHorizontalSensitivityWhileAiming,
                    swipeSensitivityWhileAiming * swipeVerticalSensitivityWhileAiming
                )
            }
            if !isAiming, swipeSensitivityWhileNotAimingEnabled {
                return (
                    swipeSensitivityWhileNotAiming * swipeHorizontalSensitivityWhileNotAiming,
                    swipeSensitivityWhileNotAiming * swipeVerticalSensitivityWhileNotAiming
                )
            }
            return (
                swipeSensitivity * swipeHorizontalSensitivity,
                swipeSensitivity * swipeVerticalSensitivity
            )
        }

        private static func bool(_ key: String, default defaultValue: Bool) -> Bool {
            ARMSX2Bridge.getINIBool(section, key: key, defaultValue: defaultValue)
        }

        private static func double(_ key: String, default defaultValue: Double) -> Double {
            Double(ARMSX2Bridge.getINIFloat(section, key: key, defaultValue: Float(defaultValue)))
        }

        private static func int(_ key: String, default defaultValue: Int) -> Int {
            Int(ARMSX2Bridge.getINIInt(section, key: key, defaultValue: Int32(defaultValue)))
        }

        private static func actionButton(_ key: String, default defaultValue: VirtualPadActionButton) -> VirtualPadActionButton {
            VirtualPadActionButton(rawValue: int(key, default: defaultValue.rawValue)) ?? defaultValue
        }

        private func setBool(_ key: String, _ value: Bool) {
            ARMSX2Bridge.setINIBool(Self.section, key: key, value: value)
        }

        private func setDouble(_ key: String, _ value: Double) {
            ARMSX2Bridge.setINIFloat(Self.section, key: key, value: Float(value))
        }

        private func setInt(_ key: String, _ value: Int) {
            ARMSX2Bridge.setINIInt(Self.section, key: key, value: Int32(value))
        }
    }
}
