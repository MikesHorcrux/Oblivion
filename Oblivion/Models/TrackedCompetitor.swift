//
//  TrackedCompetitor.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation
import Observation

public struct TrackedCompetitor: Codable, Identifiable, Equatable {
    public let id = UUID()
    public let name: String
    public let domain: String
    public let reason: String
    public let confidence: Double
    public let facts: [String]
    public let analysis: String?
    public let dateAdded: Date
    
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
    public var competitorReports: [String: DeepDiveReport] = [:]
    
    private let userDefaults = UserDefaults.standard
    private let competitorsKey = "tracked_competitors"
    private let reportsKey = "competitor_reports"
    
    public static let shared = CompetitorManager()
    
    private init() {
        loadTrackedCompetitors()
        loadReports()
    }
    
    public func addCompetitor(_ suggestion: Suggestion) {
        let trackedCompetitor = TrackedCompetitor(from: suggestion)
        
        // Check if already tracking
        if !trackedCompetitors.contains(where: { $0.domain == suggestion.domain }) {
            trackedCompetitors.append(trackedCompetitor)
            saveTrackedCompetitors()
        }
    }
    
    public func removeCompetitor(_ competitor: TrackedCompetitor) {
        trackedCompetitors.removeAll { $0.id == competitor.id }
        competitorReports.removeValue(forKey: competitor.domain)
        saveTrackedCompetitors()
        saveReports()
    }
    
    public func isTracking(_ domain: String) -> Bool {
        trackedCompetitors.contains { $0.domain == domain }
    }
    
    public func saveReport(_ report: DeepDiveReport, for domain: String) {
        competitorReports[domain] = report
        saveReports()
    }
    
    public func getReport(for domain: String) -> DeepDiveReport? {
        return competitorReports[domain]
    }
    
    private func loadTrackedCompetitors() {
        if let data = userDefaults.data(forKey: competitorsKey),
           let competitors = try? JSONDecoder().decode([TrackedCompetitor].self, from: data) {
            self.trackedCompetitors = competitors
        }
    }
    
    private func saveTrackedCompetitors() {
        if let data = try? JSONEncoder().encode(trackedCompetitors) {
            userDefaults.set(data, forKey: competitorsKey)
        }
    }
    
    private func loadReports() {
        if let data = userDefaults.data(forKey: reportsKey),
           let reports = try? JSONDecoder().decode([String: DeepDiveReport].self, from: data) {
            self.competitorReports = reports
        }
    }
    
    private func saveReports() {
        if let data = try? JSONEncoder().encode(competitorReports) {
            userDefaults.set(data, forKey: reportsKey)
        }
    }
}
