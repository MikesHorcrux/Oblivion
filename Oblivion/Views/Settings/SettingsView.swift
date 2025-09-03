//
//  SettingsView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct SettingsView: View {
    @State private var userManager = UserManager.shared
    
    var body: some View {
        NavigationView {
            Form {
                // Company Info Section
                CompanyInfoSection()
                
                // App Settings
                AppSettingsSection()
                
                // API & Data
                APISettingsSection()
                
                // Support
                SupportSection()
                
                // Debug (only in debug builds)
                #if DEBUG
                DebugSection()
                #endif
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct CompanyInfoSection: View {
    @State private var userManager = UserManager.shared
    
    var body: some View {
        Section("Company Information") {
            if let company = userManager.company {
                NavigationLink("Edit Company Info") {
                    EditCompanyView()
                }
                
                VStack(alignment: .leading) {
                    Text(company.name)
                        .font(.headline)
                    Text("\(company.industry) • \(company.region)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

struct AppSettingsSection: View {
    var body: some View {
        Section("App Settings") {
            NavigationLink("Notifications") {
                NotificationSettingsView()
            }
            
            NavigationLink("Data & Privacy") {
                DataPrivacyView()
            }
            
            NavigationLink("Export Data") {
                DataExportView()
            }
        }
    }
}

struct APISettingsSection: View {
    var body: some View {
        Section("API & Data") {
            NavigationLink("API Configuration") {
                APIConfigView()
            }
            
            NavigationLink("Data Sources") {
                DataSourcesView()
            }
        }
    }
}

struct SupportSection: View {
    var body: some View {
        Section("Support") {
            Link("Help & Documentation", destination: URL(string: "https://example.com/help")!)
            Link("Contact Support", destination: URL(string: "mailto:support@example.com")!)
            NavigationLink("About") {
                AboutView()
            }
        }
    }
}

#if DEBUG
struct DebugSection: View {
    @State private var userManager = UserManager.shared
    
    var body: some View {
        Section("Debug") {
            NavigationLink("Test API Endpoints") {
                TestAPIView()
            }
            
            Button("Reset Onboarding") {
                userManager.clearUserData()
            }
            .foregroundColor(.red)
        }
    }
}
#endif

// MARK: - Settings Detail Views (Empty)

struct EditCompanyView: View {
    var body: some View {
        Text("Edit Company Info")
            .navigationTitle("Company Info")
    }
}

struct NotificationSettingsView: View {
    var body: some View {
        Text("Notification Settings")
            .navigationTitle("Notifications")
    }
}

struct DataPrivacyView: View {
    var body: some View {
        Text("Data & Privacy Settings")
            .navigationTitle("Data & Privacy")
    }
}

struct DataExportView: View {
    var body: some View {
        Text("Export Your Data")
            .navigationTitle("Export Data")
    }
}

struct APIConfigView: View {
    var body: some View {
        Text("API Configuration")
            .navigationTitle("API Config")
    }
}

struct DataSourcesView: View {
    var body: some View {
        Text("Data Sources")
            .navigationTitle("Data Sources")
    }
}

struct AboutView: View {
    var body: some View {
        VStack {
            Text("Oblivion")
                .font(.largeTitle)
                .padding()
            
            Text("AI-powered business intelligence")
            Text("Version 1.0.0")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .navigationTitle("About")
    }
}

#Preview {
    SettingsView()
}
