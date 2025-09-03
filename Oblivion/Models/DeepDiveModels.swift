//
//  DeepDiveModels.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation

public struct DeepDiveIn: Codable, Equatable {
    public enum Depth: String, Codable, Equatable {
        case light
        case standard
        case exhaustive
    }

    public enum Style: String, Codable, Equatable {
        case consultant
        case founder
        case investor
    }

    public let domain: String
    public let businessContext: String?
    public let sections: [String]?
    public let lookbackDays: Int?
    public let depth: Depth
    public let limitNews: Int?
    public let style: Style

    public init(
        domain: String,
        businessContext: String? = nil,
        sections: [String]? = nil,
        lookbackDays: Int? = nil,
        depth: Depth,
        limitNews: Int? = nil,
        style: Style
    ) {
        self.domain = domain
        self.businessContext = businessContext
        self.sections = sections
        self.lookbackDays = lookbackDays
        self.depth = depth
        self.limitNews = limitNews
        self.style = style
    }
    
    enum CodingKeys: String, CodingKey {
        case domain
        case businessContext = "business_context"
        case sections
        case lookbackDays = "lookback_days"
        case depth
        case limitNews = "limit_news"
        case style
    }
}

public struct DeepDiveReport: Codable, Equatable {
    public let domain: String
    public let executiveBrief: String
    public let scorecard: [ScoreItem]
    public let sections: [ReportSection]
    
    enum CodingKeys: String, CodingKey {
        case domain
        case executiveBrief = "executive_brief"
        case scorecard
        case sections
    }
}

public struct ScoreItem: Codable, Equatable {
    public let name: String
    public let score: Double
    public let rationale: String
}

public struct ReportSection: Codable, Equatable {
    public let id: String
    public let title: String
    public let summary: String
    public let bullets: [String]
    public let sources: [String]
    public let quote: String?
    public let confidence: Double
    public let freshnessDays: Int?
    
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case summary
        case bullets
        case sources
        case quote
        case confidence
        case freshnessDays = "freshness_days"
    }
}
