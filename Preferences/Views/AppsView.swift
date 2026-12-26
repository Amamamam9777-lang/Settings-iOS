//
//  AppsView.swift
//  Preferences
//
//  Settings > Apps
//

import SwiftUI
import LocalAuthentication

/// View for Settings > Apps (static, visual-only list)
struct AppsView: View {
    @State private var searchText = ""
    @State private var isAuthenticating = false
    @State private var showingHidden = false
    private let path = "/System/Library/Settings/InstalledApps.settings"
    private let apps: [AppInfo] = [
        AppInfo(name: "AI Communication", icon: "VApp00", section: "A", key: "app.AI Communication"),
        AppInfo(name: "App Store", icon: "VApp01", section: "A", key: "App Store"),
        AppInfo(name: "AyuGram", icon: "VApp02", section: "A", key: "app.AyuGram"),
        AppInfo(name: "Books", icon: "VApp03", section: "B", key: "Books"),
        AppInfo(name: "Browser", icon: "VApp04", section: "B", key: "app.Browser"),
        AppInfo(name: "билайн", icon: "VApp05", section: "B", key: "app.билайн"),
        AppInfo(name: "Calculator", icon: "VApp06", section: "C", key: "app.Calculator"),
        AppInfo(name: "Calendar", icon: "VApp07", section: "C", key: "Calendar"),
        AppInfo(name: "Cape", icon: "VApp08", section: "C", key: "app.Cape"),
        AppInfo(name: "ChatGPT", icon: "VApp09", section: "C", key: "app.ChatGPT"),
        AppInfo(name: "Claude", icon: "VApp10", section: "C", key: "app.Claude"),
        AppInfo(name: "Clock", icon: "VApp11", section: "C", key: "app.Clock"),
        AppInfo(name: "Compass", icon: "VApp12", section: "C", key: "Compass"),
        AppInfo(name: "Contacts", icon: "VApp13", section: "C", key: "Contacts"),
        AppInfo(name: "CPU-x", icon: "VApp14", section: "C", key: "app.CPU-x"),
        AppInfo(name: "DeepSeek", icon: "VApp15", section: "D", key: "app.DeepSeek"),
        AppInfo(name: "Discord", icon: "VApp16", section: "D", key: "app.Discord"),
        AppInfo(name: "DUCKSlop", icon: "VApp17", section: "D", key: "app.DUCKSlop"),
        AppInfo(name: "ESign", icon: "VApp18", section: "E", key: "app.ESign"),
        AppInfo(name: "FaceTime", icon: "VApp19", section: "F", key: "FaceTime"),
        AppInfo(name: "Files", icon: "VApp20", section: "F", key: "Files"),
        AppInfo(name: "Filza-27", icon: "VApp21", section: "F", key: "app.Filza-27"),
        AppInfo(name: "Find My", icon: "VApp22", section: "F", key: "app.Find My"),
        AppInfo(name: "Fitness", icon: "VApp23", section: "F", key: "Fitness"),
        AppInfo(name: "Freeform", icon: "VApp24", section: "F", key: "Freeform"),
        AppInfo(name: "Fusvob VPN", icon: "VApp25", section: "F", key: "app.Fusvob VPN"),
        AppInfo(name: "Games", icon: "VApp26", section: "G", key: "app.Games"),
        AppInfo(name: "Gemini", icon: "VApp27", section: "G", key: "app.Gemini"),
        AppInfo(name: "GitHub", icon: "VApp28", section: "G", key: "app.GitHub"),
        AppInfo(name: "Gmail", icon: "VApp29", section: "G", key: "app.Gmail"),
        AppInfo(name: "Госключ", icon: "VApp30", section: "G", key: "app.Госключ"),
        AppInfo(name: "Госуслуги", icon: "VApp31", section: "G", key: "app.Госуслуги"),
        AppInfo(name: "Happ", icon: "VApp32", section: "H", key: "app.Happ"),
        AppInfo(name: "Health", icon: "VApp33", section: "H", key: "Health"),
        AppInfo(name: "Instagram", icon: "VApp34", section: "I", key: "app.Instagram"),
        AppInfo(name: "iTunes Store", icon: "VApp35", section: "I", key: "app.iTunes Store"),
        AppInfo(name: "Journal", icon: "VApp36", section: "J", key: "app.Journal"),
        AppInfo(name: "LocalDevVPN", icon: "VApp37", section: "L", key: "app.LocalDevVPN"),
        AppInfo(name: "Mafia II - PORT by free", icon: "VApp38", section: "M", key: "app.Mafia II - PORT by free"),
        AppInfo(name: "Magnifier", icon: "VApp39", section: "M", key: "app.Magnifier"),
        AppInfo(name: "Mail", icon: "VApp40", section: "M", key: "Mail"),
        AppInfo(name: "Maps", icon: "VApp41", section: "M", key: "Maps"),
        AppInfo(name: "MAX Web", icon: "VApp42", section: "M", key: "app.MAX Web"),
        AppInfo(name: "Measure", icon: "VApp43", section: "M", key: "Measure"),
        AppInfo(name: "Messages", icon: "VApp44", section: "M", key: "Messages"),
        AppInfo(name: "MultiAgent Lite", icon: "VApp45", section: "M", key: "app.MultiAgent Lite"),
        AppInfo(name: "MxForge", icon: "VApp46", section: "M", key: "app.MxForge"),
        AppInfo(name: "Мой МТС", icon: "VApp47", section: "M", key: "app.Мой МТС"),
        AppInfo(name: "News", icon: "VApp48", section: "N", key: "News"),
        AppInfo(name: "Notes", icon: "VApp49", section: "N", key: "Notes"),
        AppInfo(name: "Parallel", icon: "VApp50", section: "P", key: "app.Parallel"),
        AppInfo(name: "Passwords", icon: "VApp51", section: "P", key: "Passwords"),
        AppInfo(name: "Phone", icon: "VApp52", section: "P", key: "app.Phone"),
        AppInfo(name: "Photos", icon: "VApp53", section: "P", key: "Photos"),
        AppInfo(name: "Preview", icon: "VApp54", section: "P", key: "app.Preview"),
        AppInfo(name: "PUBG MOBILE", icon: "VApp55", section: "P", key: "app.PUBG1"),
        AppInfo(name: "PUBG MOBILE", icon: "VApp56", section: "P", key: "app.PUBG2"),
        AppInfo(name: "Reminders", icon: "VApp57", section: "R", key: "Reminders"),
        AppInfo(name: "Runestone", icon: "VApp58", section: "R", key: "app.Runestone"),
        AppInfo(name: "Safari", icon: "VApp59", section: "S", key: "Safari"),
        AppInfo(name: "Screen Recorder", icon: "VApp60", section: "S", key: "app.Screen Recorder"),
        AppInfo(name: "Settings", icon: "VApp61", section: "S", key: "app.Settings"),
        AppInfo(name: "SHAREit", icon: "VApp62", section: "S", key: "app.SHAREit"),
        AppInfo(name: "Shazam", icon: "VApp63", section: "S", key: "app.Shazam"),
        AppInfo(name: "SideInstaller", icon: "VApp64", section: "S", key: "app.SideInstaller"),
        AppInfo(name: "Stocks", icon: "VApp65", section: "S", key: "Stocks"),
        AppInfo(name: "Subway Surf", icon: "VApp66", section: "S", key: "app.Subway Surf"),
        AppInfo(name: "Swiftgram", icon: "VApp67", section: "S", key: "app.Swiftgram"),
        AppInfo(name: "TikTok", icon: "VApp68", section: "T", key: "app.TikTok"),
        AppInfo(name: "Tips", icon: "VApp69", section: "T", key: "app.Tips"),
        AppInfo(name: "Translate", icon: "VApp70", section: "T", key: "Translate"),
        AppInfo(name: "TV", icon: "VApp71", section: "T", key: "TV"),
        AppInfo(name: "Voice Memos", icon: "VApp72", section: "V", key: "Voice Memos"),
        AppInfo(name: "Wallet", icon: "VApp73", section: "W", key: "Wallet"),
        AppInfo(name: "Weather", icon: "VApp74", section: "W", key: "Weather"),
        AppInfo(name: "WhatsApp", icon: "VApp75", section: "W", key: "app.WhatsApp"),
        AppInfo(name: "WireGuard", icon: "VApp76", section: "W", key: "app.WireGuard"),
        AppInfo(name: "YouTube", icon: "VApp77", section: "Y", key: "app.YouTube")
    ]

    private var filteredApps: [AppInfo] {
        searchText.isEmpty ? apps : apps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        CustomList(title: "Apps".localized(path: path)) {
            if searchText.isEmpty {
                Section {
                    SLink("Default Apps".localized(path: path),
                          icon: "com.apple.graphic-icon.default-apps",
                          subtitle: "Manage default apps on device".localized(path: path),
                          destination: DefaultAppsView()
                    )
                }
            } else if filteredApps.isEmpty {
                ContentUnavailableView.search(text: searchText)
                    .listRowBackground(Color.clear)
            }

            let grouped = Dictionary(grouping: filteredApps, by: \.section)
            ForEach(grouped.keys.sorted(), id: \.self) { letter in
                Section(letter) {
                    ForEach(grouped[letter] ?? [], id: \.id) { app in
                        SLink(app.name, routeKey: app.key, icon: app.icon) {
                            destination(for: app)
                        }
                    }
                }
                .sectionIndexLabel(letter)
            }

            if searchText.isEmpty {
                Section {
                    Button(action: openHiddenApps) {
                        HStack {
                            Label {
                                Text("Hidden Apps".localized(path: path))
                            } icon: {
                                IconView("com.apple.graphic-icon.hidden-apps")
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
        }
        .searchable(
            text: $searchText,
            placement: UIDevice.iPhone ? .automatic : .toolbar,
            prompt: "Search Apps".localized(path: path)
        )
        .scrollIndicators(.hidden)
        .navigationDestination(isPresented: $showingHidden) { HiddenAppsPlaceholderView() }
    }

    /// Unlocks Hidden Apps with Face ID / Touch ID, falling back to the device passcode.
    private func openHiddenApps() {
        guard !isAuthenticating else { return }
        isAuthenticating = true
        Task { @MainActor in
            defer { isAuthenticating = false }
            let success = (try? await LAContext().evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: "Unlock Hidden Apps."
            )) ?? false
            if success {
                showingHidden = true
            }
        }
    }

    @ViewBuilder
    private func destination(for app: AppInfo) -> some View {
        switch app.name {
        case "App Store": AppStoreView()
        case "Books": BooksView()
        case "Calendar": CalendarView()
        case "Compass":
            ControllerBridgeView(
                "CompassSettings",
                controller: "CompassSettingsController",
                title: "Compass"
            )
        case "Contacts": ContactsView()
        case "FaceTime":
            ControllerBridgeView(
                "/System/Library/PrivateFrameworks/CommunicationsSetupUI.framework/CommunicationsSetupUI",
                controller: "CNFRegAppleIDSplashViewController",
                title: "FaceTime"
            )
        case "Files": FilesView()
        case "Fitness": FitnessView()
        case "Freeform":
            ControllerBridgeView(
                "FreeformSettings",
                controller: "CRLSettingsController",
                title: "Freeform"
            )
        case "Health": HealthView()
        case "Mail":
            ControllerBridgeView(
                "MobileMailSettings",
                controller: "MailSettingsPlugin",
                title: "Mail"
            )
        case "Maps": MapsView()
        case "Measure":
            ControllerBridgeView(
                "MeasureSettings",
                controller: "MeasureSettingsController",
                title: "Measure"
            )
        case "Messages": MessagesView()
        case "News": NewsView()
        case "Notes":
            ControllerBridgeView(
                "NotesSettings",
                controller: "ICSettingsPlugin",
                title: "Notes"
            )
        case "Passwords": PasswordsView()
        case "Photos": PhotosView()
        case "Reminders": RemindersView()
        case "Safari": SafariView()
        case "Stocks":
            ControllerBridgeView(
                "StocksSettings",
                controller: "SUStocksSettingsController",
                title: "Stocks"
            )
        case "Translate": TranslateView()
        case "TV":
            ControllerBridgeView(
                "TVSettings",
                controller: "TopLevelSettingsController",
                title: "TV"
            )
        case "Voice Memos":
            ControllerBridgeView(
                "VoiceMemosSettings",
                controller: "RCVoiceMemosSettingsController",
                title: "Voice Memos"
            )
        case "Weather":
            ControllerBridgeView(
                "WeatherSettings",
                controller: "WSWeatherSettingsController",
                title: "Weather"
            )
case "Wallet": WalletView()
        case "Games": FakeAppView(app: app.name, rows: [.siri, .search, .mobileData], games: true)
        case "AyuGram": FakeAppView(app: app.name, rows: [.contacts("None"), .photos("Full Access"), .microphone(true), .camera(false), .siri, .search, .notifications("Off"), .refresh, .mobileData])
        case "Instagram": FakeAppView(app: app.name, rows: [.photos("None"), .siri, .search, .notifications("Off"), .liveActivities, .refresh, .mobileData])
        case "PUBG MOBILE": FakeAppView(app: app.name, rows: [.photos("Add Photos Only"), .localNetwork, .siri, .search, .notifications("Off"), .liveActivities, .refresh, .mobileData])
        case "WhatsApp": FakeAppView(app: app.name, rows: [.contacts("Full Access"), .photos("Full Access"), .microphone(true), .camera(true), .siri, .search, .notifications("Banners, Sounds, Badges"), .liveActivities, .refresh, .mobileData], language: "Russian", defaults: true)
        default: FakeAppView(app: app.name, rows: [.siri, .search, .notifications("Off"), .refresh, .mobileData])
        }
    }
}

struct AppInfo {
    let id = UUID()
    let name: String
    let icon: String
    var section: String = ""
    var key: String = ""
    var showOnSimulator: Bool = false // used by SiriView
}

private struct HiddenAppsPlaceholderView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "square.stack.3d.up.slash.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No Hidden Apps")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

private enum FakeRow: Hashable {
    case contacts(String), photos(String), microphone(Bool), camera(Bool), notifications(String)
    case localNetwork, siri, search, liveActivities, refresh, mobileData
}

/// Visual-only settings page of a third-party app.
private struct FakeAppView: View {
    let app: String
    let rows: [FakeRow]
    var language = "English (UK)"
    var defaults = false
    var games = false
    @State private var toggles: [FakeRow: Bool] = [:]

    var body: some View {
        CustomList(title: app) {
            Section {
                ForEach(rows, id: \.self) { row(for: $0) }
            } header: {
                Text("Allow \(app) to Access")
            } footer: {
                if rows.contains(.refresh) {
                    Text("When in Low Power Mode, background app refresh is disabled.")
                }
            }
            if defaults {
                Section {
                    LabeledContent("Default Messaging App", value: "Messages")
                    LabeledContent("Default Calling App", value: "Mobile Service")
                }
            }
            Section("Preferred Language") {
                link("Language", "com.apple.graphic-icon.language", value: language)
            }
            if games {
                Section {
                    Toggle("Combine Gaming Activity", isOn: .constant(false)).disabled(true)
                }
            }
        }
    }

    @ViewBuilder
    private func row(for row: FakeRow) -> some View {
        switch row {
        case .contacts(let v): link("Contacts", "VApp13", value: v)
        case .photos(let v): link("Photos", "VApp53", value: v)
        case .microphone(let on): toggle(row, "Microphone", "com.apple.graphic-icon.microphone-access", on)
        case .camera(let on): toggle(row, "Camera", "com.apple.graphic-icon.camera", on)
        case .notifications(let v): link("Notifications", "com.apple.graphic-icon.notifications", subtitle: v)
        case .localNetwork: toggle(row, "Local Network", "com.apple.graphic-icon.local-network", false)
        case .siri: link("Siri", "com.apple.application-icon.siri")
        case .search: link("Search", "com.apple.graphic-icon.search")
        case .liveActivities: toggle(row, "Live Activities", "com.apple.graphic-icon.live-activities", true)
        case .refresh: toggle(row, "Background App Refresh", "com.apple.graphic-icon.background-app-refresh", false)
        case .mobileData: toggle(row, "Mobile Data", "com.apple.graphic-icon.cellular-settings", true)
        }
    }

    private func toggle(_ row: FakeRow, _ title: String, _ icon: String, _ initial: Bool) -> some View {
        Toggle(isOn: Binding(get: { toggles[row] ?? initial }, set: { toggles[row] = $0 })) {
            Label { Text(title) } icon: { IconView(icon) }
        }
    }

    private func link(_ title: String, _ icon: String, value: String = "", subtitle: String = "") -> some View {
        NavigationLink {
            Color(.systemGroupedBackground).ignoresSafeArea().navigationTitle(title)
        } label: {
            Label {
                LabeledContent {
                    Text(value)
                } label: {
                    Text(title)
                    if !subtitle.isEmpty { Text(subtitle) }
                }
            } icon: { IconView(icon) }
        }
    }
}

#Preview {
    NavigationStack {
        AppsView()
    }
    .environment(PrimarySettingsListModel.shared)
}
