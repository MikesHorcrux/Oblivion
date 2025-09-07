//
//  SettingsView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var userManager = UserManager.shared
    @State private var competitorManager = CompetitorManager.shared
    
    // Sheet state for TabView navigation
    @State private var showingEditCompany = false
    @State private var showingNotifications = false
    @State private var showingDataPrivacy = false
    @State private var showingDataExport = false
    @State private var showingAPIConfig = false
    @State private var showingDataSources = false
    @State private var showingAbout = false
    @State private var showingTestAPI = false
    
    var body: some View {
        Form {
            // Company Info Section
            CompanyInfoSection(
                userManager: userManager,
                showingEditCompany: $showingEditCompany
            )
            
            // App Settings
            AppSettingsSection(
                showingNotifications: $showingNotifications,
                showingDataPrivacy: $showingDataPrivacy,
                showingDataExport: $showingDataExport
            )
            
            // API & Data
            APISettingsSection(
                showingAPIConfig: $showingAPIConfig,
                showingDataSources: $showingDataSources
            )
            
            // Support
            SupportSection(showingAbout: $showingAbout)
            
            // Debug (only in debug builds)
            #if DEBUG
            DebugSection(
                userManager: userManager,
                showingTestAPI: $showingTestAPI
            )
            #endif
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            userManager.setModelContext(modelContext)
            competitorManager.setModelContext(modelContext)
        }
        // Sheet presentations for TabView navigation
        .sheet(isPresented: $showingEditCompany) {
            EditCompanyView()
        }
        .sheet(isPresented: $showingNotifications) {
            NavigationView {
                NotificationSettingsView()
            }
        }
        .sheet(isPresented: $showingDataPrivacy) {
            NavigationView {
                DataPrivacyView()
            }
        }
        .sheet(isPresented: $showingDataExport) {
            NavigationView {
                DataExportView()
            }
        }
        .sheet(isPresented: $showingAPIConfig) {
            NavigationView {
                APIConfigView()
            }
        }
        .sheet(isPresented: $showingDataSources) {
            NavigationView {
                DataSourcesView()
            }
        }
        .sheet(isPresented: $showingAbout) {
            NavigationView {
                AboutView()
            }
        }
        #if DEBUG
        .sheet(isPresented: $showingTestAPI) {
            NavigationView {
                TestAPIView()
            }
        }
        #endif
    }
}

struct CompanyInfoSection: View {
    let userManager: UserManager
    @Binding var showingEditCompany: Bool
    
    var body: some View {
        Section("Company Information") {
            if let company = userManager.company {
                Button("Edit Company Info") {
                    showingEditCompany = true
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
    @Binding var showingNotifications: Bool
    @Binding var showingDataPrivacy: Bool
    @Binding var showingDataExport: Bool
    
    var body: some View {
        Section("App Settings") {
            Button("Notifications") {
                showingNotifications = true
            }
            
            Button("Data & Privacy") {
                showingDataPrivacy = true
            }
            
            Button("Export Data") {
                showingDataExport = true
            }
        }
    }
}

struct APISettingsSection: View {
    @Binding var showingAPIConfig: Bool
    @Binding var showingDataSources: Bool
    
    var body: some View {
        Section("API & Data") {
            Button("API Configuration") {
                showingAPIConfig = true
            }
            
            Button("Data Sources") {
                showingDataSources = true
            }
        }
    }
}

struct SupportSection: View {
    @Binding var showingAbout: Bool
    
    var body: some View {
        Section("Support") {
            Link("Help & Documentation", destination: URL(string: "https://example.com/help")!)
            Link("Contact Support", destination: URL(string: "mailto:support@example.com")!)
            Button("About") {
                showingAbout = true
            }
        }
    }
}

#if DEBUG
struct DebugSection: View {
    let userManager: UserManager
    @Binding var showingTestAPI: Bool
    
    var body: some View {
        Section("Debug") {
            Button("Test API Endpoints") {
                showingTestAPI = true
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
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var userManager = UserManager.shared
    
    @State private var companyName = ""
    @State private var website = ""
    @State private var industry = ""
    @State private var region = ""
    @State private var companySize: UserCompany.CompanySize = .startup
    @State private var description = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Company Information") {
                    TextField("Company Name", text: $companyName)
                    TextField("Website", text: $website)
                    TextField("Industry", text: $industry)
                    TextField("Region", text: $region)
                }
                
                Section("Company Size") {
                    Picker("Size", selection: $companySize) {
                        ForEach(UserCompany.CompanySize.allCases, id: \.self) { size in
                            Text(size.displayName).tag(size)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                Section("Description") {
                    TextField("Company description", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section {
                    Button("Save Changes") {
                        saveChanges()
                    }
                    .disabled(companyName.isEmpty || industry.isEmpty || region.isEmpty)
                }
            }
            .navigationTitle("Edit Company")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear {
                loadCurrentCompany()
                userManager.setModelContext(modelContext)
            }
        }
    }
    
    private func loadCurrentCompany() {
        if let company = userManager.company {
            companyName = company.name
            website = company.website ?? ""
            industry = company.industry
            region = company.region
            companySize = company.size
            description = company.companyDescription ?? ""
        }
    }
    
    private func saveChanges() {
        let updatedCompany = UserCompany(
            name: companyName,
            website: website.isEmpty ? nil : website,
            industry: industry,
            region: region,
            size: companySize,
            description: description.isEmpty ? nil : description
        )
        
        userManager.saveCompany(updatedCompany)
        dismiss()
    }
}

struct NotificationSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var enableNotifications = true
    @State private var competitorAlerts = true
    @State private var reportNotifications = true
    
    var body: some View {
        Form {
            Section("Notifications") {
                Toggle("Enable Notifications", isOn: $enableNotifications)
                Toggle("Competitor Alerts", isOn: $competitorAlerts)
                    .disabled(!enableNotifications)
                Toggle("Report Notifications", isOn: $reportNotifications)
                    .disabled(!enableNotifications)
            }
            
            Section(footer: Text("Manage when Oblivion sends you notifications about competitors and reports")) {
                EmptyView()
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
}

struct DataPrivacyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var userManager = UserManager.shared
    @State private var competitorManager = CompetitorManager.shared
    
    var body: some View {
        Form {
            Section("Data Storage") {
                HStack {
                    Text("Company Data")
                    Spacer()
                    Text(userManager.company != nil ? "Stored" : "None")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Tracked Competitors")
                    Spacer()
                    Text("\(competitorManager.trackedCompetitors.count)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Generated Reports")
                    Spacer()
                    Text("\(competitorManager.trackedCompetitors.reduce(0) { $0 + $1.reports.count })")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Data Management") {
                Button("Clear All Data") {
                    clearAllData()
                }
                .foregroundColor(.red)
            }
            
            Section(footer: Text("All data is stored locally on your device. No data is shared with third parties except when making API calls to generate reports.")) {
                EmptyView()
            }
        }
        .navigationTitle("Data & Privacy")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
    
    private func clearAllData() {
        userManager.clearUserData()
        // Clear competitors will happen automatically through relationships
    }
}

struct DataExportView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var userManager = UserManager.shared
    @State private var competitorManager = CompetitorManager.shared
    @State private var isExporting = false
    
    var body: some View {
        Form {
            Section("Export Options") {
                Button("Export Company Data") {
                    exportCompanyData()
                }
                .disabled(userManager.company == nil || isExporting)
                
                Button("Export Tracked Competitors") {
                    exportCompetitorData()
                }
                .disabled(competitorManager.trackedCompetitors.isEmpty || isExporting)
                
                Button("Export All Reports") {
                    exportReportData()
                }
                .disabled(isExporting)
            }
            
            Section(footer: Text("Export your data as JSON files that can be imported into other applications")) {
                EmptyView()
            }
        }
        .navigationTitle("Export Data")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
    
    private func exportCompanyData() {
        isExporting = true
        // TODO: Implement JSON export
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isExporting = false
        }
    }
    
    private func exportCompetitorData() {
        isExporting = true
        // TODO: Implement JSON export
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isExporting = false
        }
    }
    
    private func exportReportData() {
        isExporting = true
        // TODO: Implement JSON export
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isExporting = false
        }
    }
}

struct APIConfigView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var baseURL = "http://127.0.0.1:8000"
    @State private var isTestingConnection = false
    @State private var connectionStatus: String?
    
    var body: some View {
        Form {
            Section("API Configuration") {
                TextField("Base URL", text: $baseURL)
                    .keyboardType(.URL)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }
            
            Section("Connection Test") {
                Button(isTestingConnection ? "Testing..." : "Test Connection") {
                    testConnection()
                }
                .disabled(isTestingConnection)
                
                if let status = connectionStatus {
                    Text(status)
                        .foregroundColor(status.contains("✅") ? .green : .red)
                        .font(.caption)
                }
            }
            
            Section(footer: Text("Configure the API endpoint for Obi. Default is localhost for development.")) {
                EmptyView()
            }
        }
        .navigationTitle("API Configuration")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
    
    private func testConnection() {
        isTestingConnection = true
        connectionStatus = nil
        
        Task {
            do {
                let apiService = OblivionAPIService()
                let health = try await apiService.health()
                
                await MainActor.run {
                    connectionStatus = health.ok ? "✅ Connection successful" : "❌ API not responding"
                    isTestingConnection = false
                }
            } catch {
                await MainActor.run {
                    connectionStatus = "❌ Connection failed: \(error.localizedDescription)"
                    isTestingConnection = false
                }
            }
        }
    }
}

struct DataSourcesView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Form {
            Section("Data Sources") {
                HStack {
                    Text("Competitor Discovery")
                    Spacer()
                    Text("Obi Agent")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Deep Dive Reports")
                    Spacer()
                    Text("Obi Agent")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Chat Responses")
                    Spacer()
                    Text("OpenAI GPT")
                        .foregroundColor(.secondary)
                }
            }
            
            Section(footer: Text("All data is sourced through the Obi agent API which aggregates information from multiple sources.")) {
                EmptyView()
            }
        }
        .navigationTitle("Data Sources")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Form {
            Section {
                VStack(spacing: 16) {
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 64))
                        .foregroundColor(.blue)
                    
                    Text("Oblivion")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("AI-powered business intelligence")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    
                    Text("Version 1.0.0")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
            }
            
            Section("Features") {
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.blue)
                    Text("Competitor Discovery")
                }
                
                HStack {
                    Image(systemName: "doc.text.fill")
                        .foregroundColor(.green)
                    Text("Deep Dive Reports")
                }
                
                HStack {
                    Image(systemName: "message.fill")
                        .foregroundColor(.orange)
                    Text("AI Business Advisor")
                }
                
                HStack {
                    Image(systemName: "chart.bar.fill")
                        .foregroundColor(.purple)
                    Text("Performance Analytics")
                }
            }
            
            Section("Technology") {
                HStack {
                    Text("Built with")
                    Spacer()
                    Text("SwiftUI & SwiftData")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Networking")
                    Spacer()
                    Text("AnotherFuckingNetworkingSDK")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("AI Platform")
                    Spacer()
                    Text("Obi Agent")
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
}

#Preview {
    SettingsView()
}
