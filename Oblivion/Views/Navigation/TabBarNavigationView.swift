//
//  TabBarNavigationView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct TabBarNavigationView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Dashboard")
                }
                .tag(0)
            
            CompetitorAnalysisView()
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    Text("Competitors")
                }
                .tag(1)
            
            ChatView()
                .tabItem {
                    Image(systemName: "message.fill")
                    Text("Chat")
                }
                .tag(2)
            
            ReportsView()
                .tabItem {
                    Image(systemName: "doc.text.fill")
                    Text("Reports")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gearshape.fill")
                    Text("Settings")
                }
                .tag(4)
        }
    }
}

#Preview {
    TabBarNavigationView()
}
