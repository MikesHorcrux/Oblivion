//
//  DashboardView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct DashboardView: View {
    @State private var userManager = UserManager.shared
    @State private var competitorManager = CompetitorManager.shared
    @State private var apiService = OblivionAPIService()
    @State private var isLoading = false
    @State private var recentActivity: [ActivityItem] = []
    
    var body: some View {
        ScrollView {
                VStack(spacing: 20) {
                    // Overview Cards
                    OverviewCardsView(userManager: userManager)
                    
                    // Tracked Competitors
                    if !competitorManager.trackedCompetitors.isEmpty {
                        TrackedCompetitorsView(competitorManager: competitorManager)
                    }
                    
                    // Recent Activity
                    RecentActivityView(activities: recentActivity, isLoading: isLoading)
                    
                    // Quick Actions
                    QuickActionsView()
                }
        }
        .navigationTitle("Dashboard")
        .navigationBarTitleDisplayMode(.large)
        .refreshable {
            await loadDashboardData()
        }
        .task {
            await loadDashboardData()
        }
    }
    
    private func loadDashboardData() async {
        isLoading = true
        // Simulate loading recent activity
        try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        recentActivity = ActivityItem.sampleData
        isLoading = false
    }
}

struct OverviewCardsView: View {
    let userManager: UserManager
    
    var body: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 16) {
            DashboardCard(
                title: "Company",
                value: userManager.company?.name ?? "Not Set",
                icon: "building.2.fill",
                color: .blue
            )
            
            DashboardCard(
                title: "Industry",
                value: userManager.company?.industry ?? "Not Set",
                icon: "chart.pie.fill",
                color: .green
            )
            
            DashboardCard(
                title: "Region",
                value: userManager.company?.region ?? "Not Set",
                icon: "globe",
                color: .orange
            )
            
            DashboardCard(
                title: "Team Size",
                value: userManager.company?.size.displayName ?? "Not Set",
                icon: "person.3.fill",
                color: .purple
            )
        }
        .padding()
    }
}

struct DashboardCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title2)
                Spacer()
            }
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
                .lineLimit(2)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct RecentActivityView: View {
    let activities: [ActivityItem]
    let isLoading: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Activity")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
            }
            
            if isLoading {
                HStack {
                    ProgressView()
                        .scaleEffect(0.8)
                    Text("Loading activity...")
                        .foregroundColor(.secondary)
                }
                .padding()
            } else if activities.isEmpty {
                VStack {
                    Image(systemName: "tray")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No recent activity")
                        .foregroundColor(.secondary)
                }
                .padding()
            } else {
                ForEach(activities) { activity in
                    ActivityRow(activity: activity)
                }
            }
        }
        .padding()
    }
}

struct ActivityRow: View {
    let activity: ActivityItem
    
    var body: some View {
        HStack {
            Image(systemName: activity.icon)
                .foregroundColor(activity.color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(activity.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(activity.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(activity.timestamp, style: .relative)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct QuickActionsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.title2)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                NavigationLink(destination: CompetitorAnalysisView()) {
                    QuickActionContent(
                        title: "Analyze Competitor",
                        icon: "magnifyingglass",
                        color: .blue
                    )
                }
                .buttonStyle(.plain)
                
                NavigationLink(destination: ChatView()) {
                    QuickActionContent(
                        title: "Chat with Obi",
                        icon: "message.fill",
                        color: .green
                    )
                }
                .buttonStyle(.plain)
                
                NavigationLink(destination: ReportsView()) {
                    QuickActionContent(
                        title: "Generate Report",
                        icon: "doc.text.fill",
                        color: .orange
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
    }
}

struct QuickActionContent: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .foregroundColor(.primary)
        }
        .frame(height: 80)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ActivityItem: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let timestamp: Date
    let icon: String
    let color: Color
    
    static let sampleData: [ActivityItem] = [
        ActivityItem(
            title: "Competitor Analysis",
            description: "Analyzed Stripe's payment processing",
            timestamp: Date().addingTimeInterval(-3600), // 1 hour ago
            icon: "magnifyingglass",
            color: .blue
        ),
        ActivityItem(
            title: "Chat Session",
            description: "Discussed market expansion strategy",
            timestamp: Date().addingTimeInterval(-7200), // 2 hours ago
            icon: "message.fill",
            color: .green
        ),
        ActivityItem(
            title: "Report Generated",
            description: "Q4 competitive landscape report",
            timestamp: Date().addingTimeInterval(-86400), // 1 day ago
            icon: "doc.text.fill",
            color: .orange
        )
    ]
}

struct TrackedCompetitorsView: View {
    let competitorManager: CompetitorManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Tracked Competitors")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(competitorManager.trackedCompetitors.count)")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(competitorManager.trackedCompetitors) { competitor in
                        NavigationLink(destination: CompetitorReportView(competitor: competitor)) {
                            CompetitorCardView(competitor: competitor)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding()
    }
}

struct CompetitorCardView: View {
    let competitor: TrackedCompetitor
    @State private var competitorManager = CompetitorManager.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(competitor.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text(competitor.domain)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .lineLimit(1)
                }
                
                Spacer()
                
                if competitorManager.getReport(for: competitor.domain) != nil {
                    Image(systemName: "doc.text.fill")
                        .foregroundColor(.green)
                        .font(.caption)
                }
            }
            
            Text(competitor.reason)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                Text("\(Int(competitor.confidence * 100))% match")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
                
                Spacer()
                
                Text(competitor.dateAdded, style: .relative)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(12)
        .frame(width: 200)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

#Preview {
    DashboardView()
}
