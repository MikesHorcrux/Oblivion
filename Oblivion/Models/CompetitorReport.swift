//
//  CompetitorReport.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation
import SwiftData

@Model
public final class CompetitorReport {
    public var domain: String
    public var executiveBrief: String
    public var dateGenerated: Date
    
    // Relationship to parent competitor
    public var competitor: TrackedCompetitor?
    
    // Relationship to scorecard items and sections
    @Relationship(deleteRule: .cascade) public var scorecardItems: [StoredScoreItem] = []
    @Relationship(deleteRule: .cascade) public var reportSections: [ReportSectionData] = []
    
    public init(from report: DeepDiveReport) {
        self.domain = report.domain
        self.executiveBrief = report.executiveBrief
        self.dateGenerated = Date()
        
        // Convert scorecard
        self.scorecardItems = report.scorecard.map { StoredScoreItem(from: $0) }
        
        // Convert sections
        self.reportSections = report.sections.map { ReportSectionData(from: $0) }
    }
}

@Model
public final class StoredScoreItem {
    public var name: String
    public var score: Double
    public var rationale: String
    public var report: CompetitorReport?
    
    public init(from item: ScoreItem) {
        self.name = item.name
        self.score = item.score
        self.rationale = item.rationale
    }
}

@Model 
public final class ReportSectionData {
    public var id: String
    public var title: String
    public var summary: String
    public var bullets: [String]
    public var sources: [String]
    public var quote: String?
    public var confidence: Double
    public var freshnessDays: Int?
    public var report: CompetitorReport?
    
    public init(from section: ReportSection) {
        self.id = section.id
        self.title = section.title
        self.summary = section.summary
        self.bullets = section.bullets
        self.sources = section.sources
        self.quote = section.quote
        self.confidence = section.confidence
        self.freshnessDays = section.freshnessDays
    }
}
