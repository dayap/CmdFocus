import SwiftUI

@main
struct CmdFocusApp: App {
    @StateObject private var tracker = MouseTracker()
    @Environment(\.openWindow) private var openWindow

    private let menuBarIcon: NSImage = {
        let targetSize = NSSize(width: 16, height: 16)
        let resized = NSImage(size: targetSize)

        if let original = NSImage(named: "CmdFocus") {
            resized.lockFocus()
            original.draw(
                in: NSRect(origin: .zero, size: targetSize),
                from: NSRect(origin: .zero, size: original.size),
                operation: .copy,
                fraction: 1.0
            )
            resized.unlockFocus()
        }

        resized.isTemplate = true
        return resized
    }()

    private var iconOpacity: Double {
        if tracker.isEnabled {
            return 1.0
        }
        return 0.4
    }

    var body: some Scene {
        MenuBarExtra {
            VStack(alignment: .leading, spacing: 12) {
                Text("CmdFocus Settings")
                    .font(.headline)

                Divider()

                Toggle("Enable CmdFocus", isOn: $tracker.isEnabled)
                    .toggleStyle(.checkbox)

                Toggle("Require Command (⌘) Key", isOn: $tracker.requireCommandKey)
                    .toggleStyle(.checkbox)
                    .disabled(!tracker.isEnabled)

                Toggle("Enable Hover Delay", isOn: $tracker.useHoverDelay)
                    .toggleStyle(.checkbox)
                    .disabled(!tracker.isEnabled)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Delay: \(Int(tracker.hoverDelayMs)) ms")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    Slider(
                        value: $tracker.hoverDelayMs,
                        in: 50...500,
                        step: 25
                    )
                    .disabled(!tracker.isEnabled || !tracker.useHoverDelay)
                }
                .padding(.leading, 18)

                Divider()

                Toggle("Open at Login", isOn: $tracker.launchAtLogin)
                    .toggleStyle(.checkbox)
                    .onChange(of: tracker.launchAtLogin) { _, newValue in
                        tracker.setLaunchAtLogin(newValue)
                    }

                Divider()

                HStack {
                    Button("About") {
                        NSApp.activate()
                        openWindow(id: "about")
                    }

                    Spacer()

                    Button("Quit") {
                        NSApplication.shared.terminate(nil)
                    }
                    .keyboardShortcut("q")
                }
            }
            .padding(14)
            .frame(width: 250)
            .onAppear {
                tracker.refreshLaunchAtLoginStatus()
            }
        } label: {
            Image(nsImage: menuBarIcon)
                .opacity(iconOpacity)
        }
        .menuBarExtraStyle(.window)

        Window("About CmdFocus", id: "about") {
            AboutView()
        }
        .windowResizability(.contentSize)
    }
}
