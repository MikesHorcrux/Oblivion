//
//  TrackedCompetitor.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation
import SwiftData
import Observation

@Model
public final class TrackedCompetitor {
    public var name: String
    public var domain: String
    public var reason: String
    public var confidence: Double
    public var facts: [String]
    public var analysis: String?
    public var dateAdded: Date
    
    // Relationship to reports
    @Relationship(deleteRule: .cascade) public var reports: [CompetitorReport] = []
    
    public init(from suggestion: Suggestion) {
        self.name = suggestion.name
        self.domain = suggestion.domain
        self.reason = suggestion.reason
        self.confidence = suggestion.confidence
        self.facts = suggestion.facts
        self.analysis = suggestion.analysis
        self.dateAdded = Date()
    }
}

@Observable
@MainActor
public final class CompetitorManager {
    public var trackedCompetitors: [TrackedCompetitor] = []
    public var modelContext: ModelContext?
    
    public static let shared = CompetitorManager()
    
    private init() {}
    
    public func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        loadTrackedCompetitors()
    }
    
    public func addCompetitor(_ suggestion: Suggestion) {
        guard let context = modelContext else { return }
        
        // Check if already tracking
        if !isTracking(suggestion.domain) {
            let trackedCompetitor = TrackedCompetitor(from: suggestion)
            context.insert(trackedCompetitor)
            
            do {
                try context.save()
                loadTrackedCompetitors() // Refresh list
            } catch {
                print("Failed to save competitor: \(error)")
            }
        }
    }
    
    public func removeCompetitor(_ competitor: TrackedCompetitor) {
        guard let context = modelContext else { return }
        
        context.delete(competitor)
        
        do {
            try context.save()
            loadTrackedCompetitors() // Refresh list
        } catch {
            print("Failed to remove competitor: \(error)")
        }
    }
    
    public func isTracking(_ domain: String) -> Bool {
        return trackedCompetitors.contains { $0.domain == domain }
    }
    
    public func saveReport(_ report: DeepDiveReport, for competitor: TrackedCompetitor) {
        guard let context = modelContext else { return }
        
        // Remove existing report if any
        if let existingReport = competitor.reports.first {
            context.delete(existingReport)
        }
        
        // Create new report
        let competitorReport = CompetitorReport(from: report)
        competitorReport.competitor = competitor
        competitor.reports.append(competitorReport)
        context.insert(competitorReport)
        
        do {
            try context.save()
        } catch {
            print("Failed to save report: \(error)")
        }
    }
    
    public func getReport(for domain: String) -> CompetitorReport? {
        return trackedCompetitors.first { $0.domain == domain }?.reports.first
    }
    
    private func loadTrackedCompetitors() {
        guard let context = modelContext else { return }
        
        let descriptor = FetchDescriptor<TrackedCompetitor>(sortBy: [SortDescriptor(\.dateAdded, order: .reverse)])
        do {
            self.trackedCompetitors = try context.fetch(descriptor)
        } catch {
            print("Failed to load tracked competitors: \(error)")
        }
    }
}
