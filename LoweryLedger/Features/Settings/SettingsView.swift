import SwiftUI

struct SettingsView: View {
    @AppStorage("apiBaseURL") private var apiBaseURL = "https://lowery-ledger.vercel.app"
    @State private var showBankSync = false
    @State private var showBackup = false
    
    var body: some View {
        NavigationStack {
            List {
                Section("Account") {
                    NavigationLink {
                        BankSyncSettingsView()
                    } label: {
                        Label("Bank Sync", systemImage: "building.columns")
                    }
                    
                    NavigationLink {
                        BackupSettingsView()
                    } label: {
                        Label("Backup & Restore", systemImage: "externaldrive")
                    }
                }
                
                Section("App") {
                    HStack {
                        Label("API Server", systemImage: "server.rack")
                        Spacer()
                        Text(apiBaseURL)
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                    
                    NavigationLink {
                        AboutView()
                    } label: {
                        Label("About", systemImage: "info.circle")
                    }
                }
                
                Section {
                    Link(destination: URL(string: "https://sidequestforgestudio.com")!) {
                        Label("SideQuest Forge", systemImage: "safari")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

struct BankSyncSettingsView: View {
    @State private var isConnected = false
    @State private var lastSync: Date?
    @State private var isSyncing = false
    
    var body: some View {
        List {
            Section {
                HStack {
                    Text("Status")
                    Spacer()
                    Text(isConnected ? "Connected" : "Not Connected")
                        .foregroundColor(isConnected ? .green : .secondary)
                }
                
                if let lastSync {
                    HStack {
                        Text("Last Sync")
                        Spacer()
                        Text(lastSync, format: .relative(presentation: .named))
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Section {
                Button(action: syncNow) {
                    HStack {
                        Text("Sync Now")
                        Spacer()
                        if isSyncing {
                            ProgressView()
                        }
                    }
                }
                .disabled(isSyncing || !isConnected)
            }
            
            if !isConnected {
                Section {
                    Button("Connect Bank Account") {
                        // TODO: SimpleFIN connection flow
                    }
                }
            }
        }
        .navigationTitle("Bank Sync")
    }
    
    private func syncNow() {
        isSyncing = true
        Task {
            try? await APIClient.shared.triggerBankSync()
            lastSync = Date()
            isSyncing = false
        }
    }
}

struct BackupSettingsView: View {
    @State private var lastBackup: Date?
    
    var body: some View {
        List {
            Section {
                if let lastBackup {
                    HStack {
                        Text("Last Backup")
                        Spacer()
                        Text(lastBackup, format: .dateTime)
                            .foregroundColor(.secondary)
                    }
                }
                
                Button("Create Backup") {
                    // TODO: Trigger backup
                }
                
                Button("Restore from Backup") {
                    // TODO: Restore flow
                }
            }
        }
        .navigationTitle("Backup & Restore")
    }
}

struct AboutView: View {
    var body: some View {
        List {
            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Build")
                    Spacer()
                    Text("1")
                        .foregroundColor(.secondary)
                }
            }
            
            Section {
                Link(destination: URL(string: "https://sidequestforgestudio.com/privacy")!) {
                    Text("Privacy Policy")
                }
                
                Link(destination: URL(string: "https://sidequestforgestudio.com/terms")!) {
                    Text("Terms of Service")
                }
            }
            
            Section {
                Text("LoweryLedger is a future-first financial engine. Plan your finances forward, then reconcile with reality.")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .navigationTitle("About")
    }
}

#Preview {
    SettingsView()
}
