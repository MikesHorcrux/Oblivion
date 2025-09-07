//
//  CompetitorReportView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI
import AnotherFuckingNetworkingSDK

struct CompetitorReportView: View {
    let competitor: TrackedCompetitor
    @State private var competitorManager = CompetitorManager.shared
    @State private var apiService = OblivionAPIService()
    @State private var report: DeepDiveReport?
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                CompetitorHeaderView(competitor: competitor)
                
                // Report Content
                if isLoading {
                    ProgressView("Generating deep dive report...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding()
                } else if let report = report {
                    ReportContentView(report: report)
                } else {
                    GenerateReportView(onGenerate: generateReport)
                }
            }
            .padding()
        }
        .navigationTitle(competitor.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if report != nil {
                    Button("Refresh") {
                        generateReport()
                    }
                }
            }
        }
        .onAppear {
            loadExistingReport()
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }
    
    private func loadExistingReport() {
        if let competitorReport = competitorManager.getReport(for: competitor.domain) {
            // Convert SwiftData model back to API model for display
            report = DeepDiveReport(
                domain: competitorReport.domain,
                executiveBrief: competitorReport.executiveBrief,
                scorecard: competitorReport.scorecardItems.map { ScoreItem(name: $0.name, score: $0.score, rationale: $0.rationale) },
                sections: competitorReport.reportSections.map { 
                    ReportSection(
                        id: $0.id,
                        title: $0.title,
                        summary: $0.summary,
                        bullets: $0.bullets,
                        sources: $0.sources,
                        quote: $0.quote,
                        confidence: $0.confidence,
                        freshnessDays: $0.freshnessDays
                    )
                }
            )
        }
    }
    
    private func generateReport() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let deepDiveInput = DeepDiveIn(
                    domain: competitor.domain,
                    businessContext: "Competitive analysis for \(competitor.name)",
                    depth: .standard,
                    limitNews: 8,
                    style: .consultant
                )
                
                let newReport = try await apiService.deepDive(deepDiveInput)
                
                await MainActor.run {
                    report = newReport
                    competitorManager.saveReport(newReport, for: competitor)
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    // More detailed error message for debugging
                    if let networkError = error as? NetworkError {
                        switch networkError {
                        case .decodingFailed(let decodingError):
                            errorMessage = "JSON Decoding Error: \(decodingError.localizedDescription)"
                        case .requestFailed(let statusCode, let data):
                            let responseBody = data.flatMap { String(data: $0, encoding: .utf8) } ?? "No response body"
                            errorMessage = "API Error (\(statusCode)): \(responseBody)"
                        default:
                            errorMessage = "Network Error: \(error.localizedDescription)"
                        }
                    } else {
                        errorMessage = "Failed to generate report: \(error.localizedDescription)"
                    }
                    isLoading = false
                }
            }
        }
    }
}

struct CompetitorHeaderView: View {
    let competitor: TrackedCompetitor
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(competitor.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(competitor.domain)
                        .font(.title3)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(Int(competitor.confidence * 100))%")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    
                    Text("Match Score")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(competitor.reason)
                .font(.body)
                .foregroundColor(.secondary)
            
            if !competitor.facts.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Key Facts:")
                        .font(.headline)
                    
                    ForEach(competitor.facts, id: \.self) { fact in
                        HStack(alignment: .top) {
                            Text("•")
                                .foregroundColor(.blue)
                            Text(fact)
                                .font(.subheadline)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct GenerateReportView: View {
    let onGenerate: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 64))
                .foregroundColor(.blue)
            
            VStack(spacing: 8) {
                Text("Generate Deep Dive Report")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Get detailed analysis including SWOT, market position, and strategic insights")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button("Generate Report", action: onGenerate)
                .buttonStyle(.borderedProminent)
                .font(.headline)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ReportContentView: View {
    let report: DeepDiveReport
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Executive Brief
            ReportSectionView(
                title: "Executive Brief",
                content: report.executiveBrief,
                icon: "doc.text.fill"
            )
            
            // Scorecard
            ScorecardView(scorecard: report.scorecard)
            
            // Sections
            ForEach(report.sections, id: \.id) { section in
                ReportDetailSectionView(section: section)
            }
        }
    }
}

struct ReportSectionView: View {
    let title: String
    let content: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                Text(title)
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            
            Text(content)
                .font(.body)
                .lineSpacing(4)
        }
        .padding()
        .background(Color(.systemBackground))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(.systemGray4), lineWidth: 1)
        )
    }
}

struct ScorecardView: View {
    let scorecard: [ScoreItem]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.blue)
                Text("Performance Scorecard")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(scorecard, id: \.name) { item in
                    ScoreCardItem(item: item)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(.systemGray4), lineWidth: 1)
        )
    }
}

struct ScoreCardItem: View {
    let item: ScoreItem
    
    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Text(item.name)
                    .font(.caption)
                    .fontWeight(.medium)
                Spacer()
                Text("\(Int(item.score))/10")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(scoreColor)
            }
            
            ProgressView(value: item.score, total: 10)
                .progressViewStyle(LinearProgressViewStyle(tint: scoreColor))
            
            Text(item.rationale)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(8)
        .background(Color(.systemGray6))
        .cornerRadius(8)
    }
    
    private var scoreColor: Color {
        switch item.score {
        case 8...10: return .green
        case 5...7: return .orange
        default: return .red
        }
    }
}

struct ReportDetailSectionView: View {
    let section: ReportSection
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(section.title)
                    .font(.title3)
                    .fontWeight(.semibold)
                
                Spacer()
                
                if let freshness = section.freshnessDays {
                    Text("\(freshness) days ago")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(section.summary)
                .font(.body)
                .foregroundColor(.secondary)
            
            if !section.bullets.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(section.bullets, id: \.self) { bullet in
                        HStack(alignment: .top) {
                            Text("•")
                                .foregroundColor(.blue)
                            Text(bullet)
                                .font(.subheadline)
                        }
                    }
                }
            }
            
            if let quote = section.quote {
                Text(quote)
                    .font(.body)
                    .italic()
                    .padding()
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(8)
            }
            
            HStack {
                Text("Confidence: \(Int(section.confidence * 100))%")
                    .font(.caption)
                    .foregroundColor(.green)
                
                Spacer()
                
                if !section.sources.isEmpty {
                    Text("\(section.sources.count) sources")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(.systemGray4), lineWidth: 1)
        )
    }
}

#Preview {
    NavigationView {
        CompetitorReportView(competitor: TrackedCompetitor(from: Suggestion(
            name: "Stripe",
            domain: "stripe.com",
            reason: "Leading payment processor with similar target market",
            sources: ["web"],
            quote: "Sample quote",
            confidence: 0.95,
            facts: ["Processes billions in payments", "Global presence", "Developer-focused"],
            analysis: "Strong competitor in payment processing space"
        )))
    }
}
