//
//  UserCompany.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation
import SwiftData
import Observation

@Model
public final class UserCompany {
    public var name: String
    public var website: String?
    public var industry: String
    public var region: String
    public var size: CompanySize
    public var companyDescription: String?
    public var dateCreated: Date
    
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
        self.companyDescription = description
        self.dateCreated = Date()
    }
}

@Observable
@MainActor
public final class UserManager {
    public var company: UserCompany?
    public var modelContext: ModelContext?
    
    public static let shared = UserManager()
    
    private init() {}
    
    public func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        loadUserData()
    }
    
    public func saveCompany(_ company: UserCompany) {
        guard let context = modelContext else { return }
        
        // Remove existing company if any
        if let existingCompany = self.company {
            context.delete(existingCompany)
        }
        
        // Insert new company
        context.insert(company)
        self.company = company
        
        do {
            try context.save()
        } catch {
            print("Failed to save company: \(error)")
        }
    }
    
    public func clearUserData() {
        guard let context = modelContext else { return }
        
        if let company = self.company {
            context.delete(company)
            self.company = nil
            
            do {
                try context.save()
            } catch {
                print("Failed to clear user data: \(error)")
            }
        }
    }
    
    public var isOnboarded: Bool {
        return company != nil
    }
    
    private func loadUserData() {
        guard let context = modelContext else { return }
        
        let descriptor = FetchDescriptor<UserCompany>()
        do {
            let companies = try context.fetch(descriptor)
            self.company = companies.first
        } catch {
            print("Failed to load user data: \(error)")
        }
    }
}
