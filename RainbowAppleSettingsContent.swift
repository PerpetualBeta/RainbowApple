import SwiftUI

/// App-specific settings sections shown inside JorvikSettingsView:
///  - The app-control permission, named the way System Settings names it on the
///    running macOS (Accessibility / Device Control and Data Access / System &
///    App Protection Override), with a three-state row and, on macOS 27.3+, an
///    explainer of the new grant flow
///  - Menu Bar (show/hide the status item; relaunch restores it)
///  - Menu Bar Icon (JorvikKit's standard pill settings)
///
/// Launch at Login and Updates sections are provided by JorvikSettingsView
/// itself, so they don't need to appear here.
struct RainbowAppleSettingsContent: View {
    var onPillChanged: () -> Void

    @StateObject private var accessibility = JorvikPermissionWatcher.accessibility()
    @State private var showingExplainer = false

    var body: some View {
        Section(JorvikPermissionWatcher.accessibilityPaneTitle) {
            HStack {
                Text("Menu-bar control")
                Spacer()
                statusView
            }
            if accessibility.isLimited {
                Text("Chosen apps only. Every menu-bar read still fails. The full grant is required: remove this entry and grant Override System Protections.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .sheet(isPresented: $showingExplainer) {
            explainerSheet
        }

        MenuBarVisibilitySettings()

        MenuBarPillSettings(onChanged: onPillChanged)
    }

    @ViewBuilder
    private var statusView: some View {
        if accessibility.isGranted && !accessibility.isLimited {
            Label("Granted", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .font(.caption)
        } else if accessibility.isLimited {
            Label("Limited", systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .font(.caption)
            Button("Fix…") { grant() }
                .font(.caption)
        } else {
            Button("Grant Access") { grant() }
                .font(.caption)
        }
    }

    private func grant() {
        // On macOS 27.3+ this shows no prompt: it registers the app as a
        // requester, which is what puts it under Recently Requested in the
        // pane's + menu. On older macOS it shows the system prompt.
        JorvikPermissionWatcher.promptForAccessibility()
        if JorvikPermissionWatcher.usesProtectionOverride {
            showingExplainer = true
        }
    }

    private var explainerSheet: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Granting full control")
                .font(.headline)
            Text("macOS 27.3 changed this permission. RainbowApple reads the menu bar to draw the Apple logo and track menus, so it needs the full grant.")
            Text("In System Settings:")
            VStack(alignment: .leading, spacing: 8) {
                stepRow(1, "Press + and choose RainbowApple under Recently Requested. If it is not listed yet, wait a few seconds and press + again.")
                stepRow(2, "Choose Override System Protections. Choose Apps looks safer but does not work for menu-bar apps: every read still fails.")
                stepRow(3, "Confirm the warnings and enter your password.")
            }
            .font(.callout)
            HStack {
                Button("Open System Settings") {
                    JorvikPermissionWatcher.openSettings(pane: .accessibility)
                }
                Spacer()
                Button("Close") { showingExplainer = false }
            }
        }
        .padding()
        .frame(width: 440)
    }

    // Label ellipsises long text in a constrained sheet instead of wrapping, so
    // the rows are built by hand: icon and text side by side, text free to grow.
    private func stepRow(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "\(number).circle")
                .foregroundStyle(.secondary)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}