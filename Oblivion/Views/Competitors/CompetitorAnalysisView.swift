//
//  CompetitorAnalysisView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI

struct CompetitorAnalysisView: View {
    @State private var userManager = UserManager.shared
    @State private var apiService = OblivionAPIService()
    @State private var searchText = ""
    @State private var isSearching = false
    @State private var competitors: [Suggestion] = []
    @State private var errorMessage: String?
    @State private var showingDiscoverySheet = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Search Section
            CompetitorSearchView(
                searchText: $searchText,
                isSearching: isSearching,
                onSearch: discoverCompetitors
            )
            
            // Results/Content
            if isSearching {
                ProgressView("Discovering competitors...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if competitors.isEmpty {
                CompetitorEmptyStateView(onDiscover: { showingDiscoverySheet = true })
            } else {
                CompetitorResultsView(competitors: competitors)
            }
        }
        .navigationTitle("Competitors")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingDiscoverySheet) {
            CompetitorDiscoverySheet(
                userManager: userManager,
                apiService: apiService,
                onCompetitorsFound: { newCompetitors in
                    competitors = newCompetitors
                }
            )
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "")
        }
    }
    
    private func discoverCompetitors() {
        guard let company = userManager.company, !searchText.isEmpty else { return }
        
        isSearching = true
        errorMessage = nil
        
        Task {
            do {
                let businessInput = BusinessIn(
                    businessName: searchText,
                    website: company.website,
                    category: company.industry,
                    region: company.region,
                    limit: 8
                )
                
                let result = try await apiService.discoverCompetitors(businessInput)
                
                await MainActor.run {
                    competitors = result.suggestions
                    isSearching = false
                }
            } catch {
                await MainActor.run {
                    errorMessage = "Failed to discover competitors: \(error.localizedDescription)"
                    isSearching = false
                }
            }
        }
    }
}

struct CompetitorSearchView: View {
    @Binding var searchText: String
    let isSearching: Bool
    let onSearch: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                TextField("Enter company name to analyze...", text: $searchText)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        onSearch()
                    }
                
                Button("Search", action: onSearch)
                    .disabled(searchText.isEmpty || isSearching)
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }
}

struct CompetitorEmptyStateView: View {
    let onDiscover: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass.circle")
                .font(.system(size: 64))
                .foregroundColor(.blue)
            
            VStack(spacing: 8) {
                Text("Discover Competitors")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Search for competitors or use our discovery tool to find companies in your industry")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button("Start Discovery", action: onDiscover)
                .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct CompetitorResultsView: View {
    let competitors: [Suggestion]
    
    var body: some View {
        List(competitors, id: \.domain) { competitor in
            CompetitorRowView(competitor: competitor)
        }
    }
}

struct CompetitorRowView: View {
    let competitor: Suggestion
    @State private var competitorManager = CompetitorManager.shared
    @State private var showingReport = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(competitor.name)
                        .font(.headline)
                    
                    Text(competitor.domain)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(Int(competitor.confidence * 100))%")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                    
                    Text("Confidence")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Text(competitor.reason)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)
            
            HStack {
                if competitorManager.isTracking(competitor.domain) {
                    if let trackedCompetitor = competitorManager.trackedCompetitors.first(where: { $0.domain == competitor.domain }) {
                        NavigationLink(destination: CompetitorReportView(competitor: trackedCompetitor)) {
                            HStack {
                                Image(systemName: "doc.text.fill")
                                Text("View Report")
                            }
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                        }
                        .buttonStyle(.plain)
                    }
                } else {
                    Button(action: {
                        competitorManager.addCompetitor(competitor)
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Track Competitor")
                        }
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                    }
                    .buttonStyle(.plain)
                }
                
                Spacer()
            }
        }
        .padding(.vertical, 4)
    }
}

struct CompetitorDiscoverySheet: View {
    let userManager: UserManager
    let apiService: OblivionAPIService
    let onCompetitorsFound: ([Suggestion]) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Auto-discover competitors based on your company profile")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                
                if let company = userManager.company {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Company: \(company.name)")
                        Text("Industry: \(company.industry)")
                        Text("Region: \(company.region)")
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                
                Button(isLoading ? "Discovering..." : "Discover Competitors") {
                    discoverCompetitors()
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Discovery")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func discoverCompetitors() {
        guard let company = userManager.company else { return }
        
        isLoading = true
        
        Task {
            do {
                let businessInput = BusinessIn(
                    businessName: company.name,
                    website: company.website,
                    category: company.industry,
                    region: company.region,
                    limit: 10
                )
                
                let result = try await apiService.discoverCompetitors(businessInput)
                
                await MainActor.run {
                    onCompetitorsFound(result.suggestions)
                    isLoading = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    // Handle error
                }
            }
        }
    }
}

struct SavedCompetitorsView: View {
    var body: some View {
        VStack {
            Text("Saved Competitors")
            Text("(List of tracked competitors with quick actions)")
        }
        .padding()
    }
}

struct CompetitorDetailView: View {
    let competitor: String
    
    var body: some View {
        ScrollView {
            VStack {
                Text("Competitor Detail: \(competitor)")
                
                // Deep dive sections
                CompetitorOverviewView()
                CompetitorMetricsView()
                CompetitorNewsView()
                CompetitorAnalysisView()
            }
        }
        .navigationTitle(competitor)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CompetitorOverviewView: View {
    var body: some View {
        VStack {
            Text("Overview")
            Text("(Company info, key metrics, scorecard)")
        }
        .padding()
    }
}

struct CompetitorMetricsView: View {
    var body: some View {
        VStack {
            Text("Key Metrics")
            Text("(Performance indicators, market position)")
        }
        .padding()
    }
}

struct CompetitorNewsView: View {
    var body: some View {
        VStack {
            Text("Recent News")
            Text("(Latest updates, announcements)")
        }
        .padding()
    }
}

struct CompetitorAnalysisDetailView: View {
    var body: some View {
        VStack {
            Text("Analysis")
            Text("(Strengths, weaknesses, opportunities)")
        }
        .padding()
    }
}

#Preview {
    CompetitorAnalysisView()
}
