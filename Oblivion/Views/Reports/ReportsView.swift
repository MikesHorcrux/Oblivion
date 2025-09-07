//
//  ReportsView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct ReportsView: View {
    @State private var competitorManager = CompetitorManager.shared
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Tracked Competitors Reports
                if !competitorManager.trackedCompetitors.isEmpty {
                    CompetitorReportsSection(competitorManager: competitorManager)
                }
                
                // Report Templates
                ReportTemplatesView()
                
                // Recent Activity
                if competitorManager.trackedCompetitors.isEmpty {
                    EmptyReportsView()
                }
            }
            .padding()
        }
        .navigationTitle("Reports")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct CompetitorReportsSection: View {
    let competitorManager: CompetitorManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Competitor Reports")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Text("\(competitorManager.trackedCompetitors.count) tracked")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(competitorManager.trackedCompetitors) { competitor in
                    NavigationLink(destination: CompetitorReportView(competitor: competitor)) {
                        CompetitorReportCard(
                            competitor: competitor,
                            hasReport: !competitor.reports.isEmpty
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct CompetitorReportCard: View {
    let competitor: TrackedCompetitor
    let hasReport: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(competitor.name)
                        .font(.headline)
                        .lineLimit(1)
                    
                    Text(competitor.domain)
                        .font(.caption)
                        .foregroundColor(.blue)
                        .lineLimit(1)
                }
                
                Spacer()
                
                Image(systemName: hasReport ? "doc.text.fill" : "doc.text")
                    .foregroundColor(hasReport ? .green : .gray)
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
                
                Text(hasReport ? "Report Ready" : "Generate Report")
                    .font(.caption2)
                    .fontWeight(.medium)
                    .foregroundColor(hasReport ? .green : .orange)
            }
        }
        .padding(12)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct ReportTemplatesView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Report Templates")
                .font(.title2)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ReportTemplateCard(
                    title: "SWOT Analysis",
                    description: "Strengths, weaknesses, opportunities, and threats",
                    icon: "chart.bar.xaxis",
                    color: .blue
                )
                
                ReportTemplateCard(
                    title: "Market Position",
                    description: "Competitive positioning and market share",
                    icon: "target",
                    color: .green
                )
                
                ReportTemplateCard(
                    title: "Strategic Insights",
                    description: "Strategic recommendations and opportunities",
                    icon: "lightbulb.fill",
                    color: .orange
                )
            }
        }
    }
}

struct ReportTemplateCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .multilineTextAlignment(.center)
            
            Text(description)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .padding(12)
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct EmptyReportsView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 64))
                .foregroundColor(.blue)
            
            VStack(spacing: 8) {
                Text("No Reports Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Start by tracking competitors to generate detailed reports and analysis")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            NavigationLink(destination: CompetitorAnalysisView()) {
                HStack {
                    Image(systemName: "magnifyingglass")
                    Text("Discover Competitors")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .background(Color.blue)
                .cornerRadius(8)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    ReportsView()
}
