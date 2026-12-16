import SwiftUI

/// App-specific settings sections shown inside JorvikSettingsView:
///  - The app-control permission, via JorvikKit's shared section: three-state
///    row, the macOS 27.3 explainer of the new grant flow, and the section
///    named the way System Settings names the permission on the running macOS
///  - Menu Bar (show/hide the status item; relaunch restores it)
///  - Menu Bar Icon (JorvikKit's standard pill settings)
///
/// Launch at Login and Updates sections are provided by JorvikSettingsView
/// itself, so they don't need to appear here.
struct RainbowAppleSettingsContent: View {
    var onPillChanged: () -> Void

    var body: some View {
        AccessibilityPermissionSettings(
            appName: "RainbowApple",
            purpose: "reads the menu bar to draw the Apple logo and track menus, so it needs the full grant.",
            rowLabel: "Menu-bar control",
            limitedCaption: "Chosen apps only. Every menu-bar read still fails. The full grant is required: remove this entry and grant Override System Protections."
        )

        MenuBarVisibilitySettings()

        MenuBarPillSettings(onChanged: onPillChanged)
    }
}