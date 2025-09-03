//
//  UserCompany.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation
import Observation

public struct UserCompany: Codable, Equatable {
    public let name: String
    public let website: String?
    public let industry: String
    public let region: String
    public let size: CompanySize
    public let description: String?
    
    public enum CompanySize: String, CaseIterable, Codable {
        case startup = "1-10"
        case small = "11-50" 
        case medium = "51-200"
        case large = "201-1000"
        case enterprise = "1000+"
        
        public var displayName: String {
            switch self {
            case .startup: return "Startup (1-10 employees)"
            case .small: return "Small (11-50 employees)"
            case .medium: return "Medium (51-200 employees)"
            case .large: return "Large (201-1000 employees)"
            case .enterprise: return "Enterprise (1000+ employees)"
            }
        }
    }
    
    public init(name: String, website: String?, industry: String, region: String, size: CompanySize, description: String?) {
        self.name = name
        self.website = website
        self.industry = industry
        self.region = region
        self.size = size
        self.description = description
    }
}

@Observable
@MainActor
public final class UserManager {
    public var company: UserCompany?
    public var isOnboarded: Bool = false
    
    private let userDefaults = UserDefaults.standard
    private let companyKey = "user_company"
    private let onboardedKey = "is_onboarded"
    
    public static let shared = UserManager()
    
    private init() {
        loadUserData()
    }
    
    public func saveCompany(_ company: UserCompany) {
        self.company = company
        self.isOnboarded = true
        
        if let data = try? JSONEncoder().encode(company) {
            userDefaults.set(data, forKey: companyKey)
        }
        userDefaults.set(true, forKey: onboardedKey)
    }
    
    public func clearUserData() {
        self.company = nil
        self.isOnboarded = false
        userDefaults.removeObject(forKey: companyKey)
        userDefaults.removeObject(forKey: onboardedKey)
    }
    
    private func loadUserData() {
        isOnboarded = userDefaults.bool(forKey: onboardedKey)
        
        if let data = userDefaults.data(forKey: companyKey),
           let company = try? JSONDecoder().decode(UserCompany.self, from: data) {
            self.company = company
        }
    }
}
