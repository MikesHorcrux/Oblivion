//
//  SidebarNavigationView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct SidebarNavigationView: View {
    @State private var selectedSection: NavigationSection? = .dashboard
    
    var body: some View {
        NavigationSplitView {
            SidebarView(selectedSection: $selectedSection)
        } detail: {
            DetailContentView(selectedSection: selectedSection)
        }
    }
}

struct SidebarView: View {
    @Binding var selectedSection: NavigationSection?
    
    var body: some View {
        List(NavigationSection.allCases, id: \.self, selection: $selectedSection) { section in
            NavigationLink(value: section) {
                Label(section.title, systemImage: section.iconName)
            }
        }
        .navigationTitle("Oblivion")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct DetailContentView: View {
    let selectedSection: NavigationSection?
    
    var body: some View {
        Group {
            switch selectedSection {
            case .dashboard:
                DashboardView()
            case .competitors:
                CompetitorAnalysisView()
            case .chat:
                ChatView()
            case .reports:
                ReportsView()
            case .settings:
                SettingsView()
            case .none:
                WelcomeDetailView()
            }
        }
    }
}

struct WelcomeDetailView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 64))
                .foregroundColor(.blue)
            
            Text("Welcome to Oblivion")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Select a section from the sidebar to get started")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .navigationTitle("Welcome")
        .navigationBarTitleDisplayMode(.inline)
    }
}

enum NavigationSection: String, CaseIterable {
    case dashboard = "dashboard"
    case competitors = "competitors"
    case chat = "chat"
    case reports = "reports"
    case settings = "settings"
    
    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .competitors: return "Competitors"
        case .chat: return "Chat"
        case .reports: return "Reports"
        case .settings: return "Settings"
        }
    }
    
    var iconName: String {
        switch self {
        case .dashboard: return "chart.bar.fill"
        case .competitors: return "magnifyingglass"
        case .chat: return "message.fill"
        case .reports: return "doc.text.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

#Preview {
    SidebarNavigationView()
}
