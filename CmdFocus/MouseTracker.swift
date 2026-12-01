import AppKit
import ApplicationServices
import Combine
import ServiceManagement

final class MouseTracker: ObservableObject {
    @Published var isEnabled = true
    @Published var requireCommandKey = true
    @Published var useHoverDelay = true
    @Published var hoverDelayMs: Double = 50
    @Published var launchAtLogin = false

    private var timer: Timer?
    private var focusWorkItem: DispatchWorkItem?
    private var lastX = -1
    private var lastY = -1
    private var wasCommandPressed = false
    private var lastActivatedWindow: AXUIElement?

    private let systemWideElement = AXUIElementCreateSystemWide()

    init() {
        refreshLaunchAtLoginStatus()
        requestAccessibilityPermissionIfNeeded()
        startTracking()
    }

    deinit {
        timer?.invalidate()
        cancelPendingFocus()
    }

    func refreshLaunchAtLoginStatus() {
        launchAtLogin = (SMAppService.mainApp.status == .enabled)
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Failed to update Launch at Login: \(error.localizedDescription)")
        }

        refreshLaunchAtLoginStatus()
    }

    private func requestAccessibilityPermissionIfNeeded() {
        let promptKey = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [promptKey: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    private func startTracking() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.03, repeats: true) { [weak self] _ in
            guard let self else { return }

            if self.isEnabled {
                self.evaluateTrigger()
            } else {
                self.cancelPendingFocus()
            }
        }
    }

    private func cancelPendingFocus() {
        focusWorkItem?.cancel()
        focusWorkItem = nil
    }

    private func isCommandKeyPressed() -> Bool {
        let flags = CGEventSource.flagsState(.combinedSessionState)
        return flags.contains(.maskCommand)
    }

    private func evaluateTrigger() {
        let commandDown = isCommandKeyPressed()

        if requireCommandKey && !commandDown {
            wasCommandPressed = false
            lastActivatedWindow = nil
            cancelPendingFocus()
            return
        }

        guard let event = CGEvent(source: nil) else {
            return
        }

        let point = event.location
        let x = Int(point.x)
        let y = Int(point.y)

        let mouseMoved = (x != lastX || y != lastY)
        let commandJustPressed = (commandDown && !wasCommandPressed)

        lastX = x
        lastY = y
        wasCommandPressed = commandDown

        guard mouseMoved || commandJustPressed else {
            return
        }

        cancelPendingFocus()

        if useHoverDelay {
            let delaySeconds = hoverDelayMs / 1000.0
            let workItem = DispatchWorkItem { [weak self] in
                self?.focusWindowAt(point: point)
            }
            focusWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + delaySeconds, execute: workItem)
        } else {
            focusWindowAt(point: point)
        }
    }

    private func raiseWindow(_ axWindow: AXUIElement) {
        AXUIElementSetAttributeValue(axWindow, kAXMainAttribute as CFString, kCFBooleanTrue)
        AXUIElementSetAttributeValue(axWindow, kAXFocusedAttribute as CFString, kCFBooleanTrue)
        AXUIElementPerformAction(axWindow, kAXRaiseAction as CFString)
    }

    private func focusWindowAt(point: CGPoint) {
        if requireCommandKey && !isCommandKeyPressed() {
            return
        }

        var elementRef: AXUIElement?
        let result = AXUIElementCopyElementAtPosition(
            systemWideElement,
            Float(point.x),
            Float(point.y),
            &elementRef
        )

        guard result == .success, let element = elementRef else {
            return
        }

        var windowRef: CFTypeRef?
        let windowResult = AXUIElementCopyAttributeValue(
            element,
            kAXWindowAttribute as CFString,
            &windowRef
        )

        guard
            windowResult == .success,
            let windowValue = windowRef,
            CFGetTypeID(windowValue) == AXUIElementGetTypeID()
        else {
            return
        }

        let axWindow = unsafeBitCast(windowValue, to: AXUIElement.self)

        var pid: pid_t = 0
        AXUIElementGetPid(element, &pid)

        guard
            pid != ProcessInfo.processInfo.processIdentifier,
            let targetApp = NSRunningApplication(processIdentifier: pid)
        else {
            return
        }

        if let previousWindow = lastActivatedWindow,
           CFEqual(axWindow, previousWindow),
           targetApp.isActive {
            return
        }

        lastActivatedWindow = axWindow

        let wasInactive = !targetApp.isActive
        if wasInactive {
            let axApp = AXUIElementCreateApplication(pid)
            AXUIElementSetAttributeValue(axApp, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
            targetApp.activate()
        }

        raiseWindow(axWindow)

        if wasInactive {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.015) { [weak self] in
                self?.raiseWindow(axWindow)
            }
        }
    }
}
