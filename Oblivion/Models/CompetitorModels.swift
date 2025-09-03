//
//  CompetitorModels.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation

public struct BusinessIn: Codable, Equatable {
    public let businessName: String
    public let website: String?
    public let category: String?
    public let region: String?
    public let limit: Int?

    public init(businessName: String, website: String? = nil, category: String? = nil, region: String? = nil, limit: Int? = nil) {
        self.businessName = businessName
        self.website = website
        self.category = category
        self.region = region
        self.limit = limit
    }
    
    enum CodingKeys: String, CodingKey {
        case businessName = "business_name"
        case website
        case category
        case region
        case limit
    }
}

public struct CompetitorList: Codable, Equatable {
    public let suggestions: [Suggestion]
}

public struct Suggestion: Codable, Equatable {
    public let name: String
    public let domain: String
    public let reason: String
    public let sources: [String]
    public let quote: String
    public let confidence: Double
    public let facts: [String]
    public let analysis: String?
}
