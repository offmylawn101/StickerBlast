import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var settingsStore: SettingsStore
    @EnvironmentObject var telegramClient: TelegramClient
    @StateObject private var accessibilityChecker = AccessibilityChecker()
    @StateObject private var profileManager = AppProfileManager()
    
    @State private var selectedTab: SettingsTab = .general
    
    enum SettingsTab: String, CaseIterable {
        case general = "General"
        case hotkeys = "Hotkeys"
        case apps = "Apps"
        case telegram = "Telegram"
        case advanced = "Advanced"
        
        var icon: String {
            switch self {
            case .general: return "gear"
            case .hotkeys: return "keyboard"
            case .apps: return "app.badge"
            case .telegram: return "paperplane"
            case .advanced: return "slider.horizontal.3"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            // Sidebar
            List(SettingsTab.allCases, id: \.self, selection: $selectedTab) { tab in
                Label(tab.rawValue, systemImage: tab.icon)
                    .tag(tab)
            }
            .listStyle(.sidebar)
            .frame(minWidth: 150)
            
            // Content
            Group {
                switch selectedTab {
                case .general:
                    GeneralSettingsView()
                case .hotkeys:
                    HotkeySettingsView()
                case .apps:
                    AppProfilesView()
                case .telegram:
                    TelegramSettingsView()
                case .advanced:
                    AdvancedSettingsView()
                }
            }
            .frame(minWidth: 400)
            .environmentObject(settingsStore)
            .environmentObject(telegramClient)
            .environmentObject(accessibilityChecker)
            .environmentObject(profileManager)
        }
        .frame(width: 600, height: 500)
        .onAppear {
            accessibilityChecker.checkStatus()
        }
    }
}

struct GeneralSettingsView: View {
    @EnvironmentObject var settingsStore: SettingsStore
    @EnvironmentObject var accessibilityChecker: AccessibilityChecker
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("General")
                .font(.title2)
                .fontWeight(.semibold)
            
            // Permissions
            GroupBox("Permissions") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: accessibilityChecker.isGranted ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(accessibilityChecker.isGranted ? .green : .red)
                        
                        Text("Accessibility Permission")
                        
                        Spacer()
                        
                        if !accessibilityChecker.isGranted {
                            Button("Grant Permission") {
                                accessibilityChecker.requestPermission()
                            }
                        }
                    }
                    
                    Text("Required to paste stickers into other apps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Paste Settings
            GroupBox("Paste Settings") {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Max paste size:")
                        Spacer()
                        TextField("Size", value: $settingsStore.maxPasteSize, formatter: NumberFormatter())
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                        Text("px")
                    }
                    
                    HStack {
                        Text("Paste delay:")
                        Spacer()
                        TextField("Delay", value: $settingsStore.pasteDelayMs, formatter: NumberFormatter())
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                        Text("ms")
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .onChange(of: settingsStore.maxPasteSize) { _ in settingsStore.save() }
        .onChange(of: settingsStore.pasteDelayMs) { _ in settingsStore.save() }
    }
}

struct HotkeySettingsView: View {
    @EnvironmentObject var settingsStore: SettingsStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Hotkeys")
                .font(.title2)
                .fontWeight(.semibold)
            
            GroupBox("Global Hotkey") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Show sticker picker:")
                        Spacer()
                        Text(settingsStore.globalHotKey)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.secondary.opacity(0.2))
                            .cornerRadius(4)
                        Button("Change") {
                            // TODO: Implement hotkey recorder
                        }
                        .disabled(true) // TODO: Remove when implemented
                    }
                    
                    Text("Click to record a new hotkey combination")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

struct AppProfilesView: View {
    @EnvironmentObject var profileManager: AppProfileManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("App Profiles")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Customize how stickers are pasted in different apps")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            List {
                ForEach(Array(profileManager.profiles.values), id: \.id) { profile in
                    AppProfileRow(profile: profile)
                }
            }
            .listStyle(.plain)
            
            Spacer()
        }
        .padding()
    }
}

struct AppProfileRow: View {
    let profile: AppProfile
    @EnvironmentObject var profileManager: AppProfileManager
    
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(profileManager.getAppName(for: profile.bundleId))
                    .fontWeight(.medium)
                
                Text("\(profile.pasteMethod.rawValue.capitalized), \(profile.pasteDelayMs)ms delay")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Button("Edit") {
                // TODO: Show profile editor
            }
        }
        .padding(.vertical, 4)
    }
}

struct TelegramSettingsView: View {
    @EnvironmentObject var telegramClient: TelegramClient
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Telegram")
                .font(.title2)
                .fontWeight(.semibold)
            
            GroupBox("Connection") {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: telegramClient.isConnected ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .foregroundColor(telegramClient.isConnected ? .green : .red)
                        
                        Text(telegramClient.isConnected ? "Connected" : "Not connected")
                        
                        Spacer()
                        
                        if !telegramClient.isConnected {
                            Button("Login") {
                                telegramClient.startQRCodeLogin()
                            }
                        }
                    }
                    
                    if let qrUrl = telegramClient.qrCodeUrl {
                        Text("Scan QR code in Telegram app:")
                            .font(.caption)
                        
                        // TODO: Show QR code
                        Text(qrUrl)
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

struct AdvancedSettingsView: View {
    @EnvironmentObject var settingsStore: SettingsStore
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Advanced")
                .font(.title2)
                .fontWeight(.semibold)
            
            GroupBox("Animation (V2)") {
                VStack(alignment: .leading, spacing: 8) {
                    Toggle("Enable animated GIFs", isOn: $settingsStore.animatedGifEnabled)
                        .disabled(true) // V2 feature
                    
                    Toggle("Enable animated PNGs", isOn: $settingsStore.animatedApngEnabled)
                        .disabled(true) // V2 feature
                    
                    Toggle("Static fallback for animated stickers", isOn: $settingsStore.staticFallbackEnabled)
                }
            }
            
            Spacer()
        }
        .padding()
    }
}

#if DEBUG
struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(SettingsStore())
            .environmentObject(TelegramClient())
    }
}
#endif