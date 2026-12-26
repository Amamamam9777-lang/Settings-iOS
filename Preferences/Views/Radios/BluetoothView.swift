//
//  BluetoothView.swift
//  Preferences
//
//  Settings > Bluetooth
//

import SwiftUI

struct BluetoothView: View {
    @AppStorage("Bluetooth") private var bluetoothEnabled = true
    @AppStorage("DeviceName") private var deviceName = UIDevice.current.model
    @State private var showingHelpSheet = false
    @State private var titleVisible = false
    let path = "/System/Library/PreferenceBundles/BluetoothSettings.bundle"
    let table = "Devices"
    
    var body: some View {
        CustomList(title: titleVisible ? "BLUETOOTH".localized(path: path, table: table) : "") {
            Section {
                Placard(
                    title: "BLUETOOTH".localized(path: path, table: table),
                    icon: "com.apple.graphic-icon.bluetooth",
                    description: """
                                \("BLUETOOTHPLACARDINFO".localized(path: path, table: table))
                                [\("LEARN_MORE".localized(path: path, table: table))](pref://helpkit)
                                """,
                    isVisible: $titleVisible
                )
                
                Toggle("BLUETOOTH".localized(path: path, table: table), isOn: $bluetoothEnabled.animation())
            } footer: {
                if bluetoothEnabled {
                    Text("DISCOVERABLE".localized(path: path, table: table, deviceName))
                } else {
                    Text("POWER_OFF_WARNING".localized(path: path, table: table))
                }
            }
            
            if bluetoothEnabled {
                Section {
                } header: {
                    HStack {
                        Text("DEVICES".localized(path: path, table: table))
                        ProgressView()
                            .padding(.horizontal, 1)
                    }
                } footer: {
                    if UIDevice.iPhone {
                        Text(.init("APPLE_WATCH_FOOTER_TEXT".localized(path: path, table: table,  "[\("APPLE_WATCH_APP_LINK".localized(path: path, table: table))](itms-watchs://)")))
                    }
                }
            }
        }
        .onOpenURL { url in
            if url.absoluteString == "pref://helpkit" {
                showingHelpSheet = true
            }
        }
        .sheet(isPresented: $showingHelpSheet) {
            HLPHelpViewController(topicID: UIDevice.iPhone ? "iph3c50f191" : "ipad997da4cf")
                .ignoresSafeArea(edges: .bottom)
                .interactiveDismissDisabled()
        }
    }
}

#Preview {
    NavigationStack {
        BluetoothView()
    }
}
