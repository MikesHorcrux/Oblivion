//
//  OblivionAPIService.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation
import AnotherFuckingNetworkingSDK

// MARK: - AFN Request Types

public struct HealthRequest: Request {
    public typealias ReturnType = HealthResponse
    
    public var path: String { "healthz" }
    
    public init() {}
}

public struct ChatRequest: Request {
    public typealias ReturnType = ChatOut
    
    public let input: ChatIn
    
    public var path: String { "v1/obi:chat" }
    public var method: HTTPMethod { .post }
    
    public var headers: [String: String]? {
        ["Content-Type": "application/json"]
    }
    
    public var body: Data? {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return try? encoder.encode(input)
    }
    
    public init(input: ChatIn) {
        self.input = input
    }
}

public struct CompetitorDiscoverRequest: Request {
    public typealias ReturnType = CompetitorList
    
    public let input: BusinessIn
    
    public var path: String { "v1/competitors:discover" }
    public var method: HTTPMethod { .post }
    
    public var headers: [String: String]? {
        ["Content-Type": "application/json"]
    }
    
    public var body: Data? {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return try? encoder.encode(input)
    }
    
    public init(input: BusinessIn) {
        self.input = input
    }
}

public struct DeepDiveRequest: Request {
    public typealias ReturnType = DeepDiveReport
    
    public let input: DeepDiveIn
    
    public var path: String { "v1/competitors:deep-dive" }
    public var method: HTTPMethod { .post }
    
    public var headers: [String: String]? {
        ["Content-Type": "application/json"]
    }
    
    public var body: Data? {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return try? encoder.encode(input)
    }
    
    public init(input: DeepDiveIn) {
        self.input = input
    }
}

// MARK: - API Service

public final class OblivionAPIService {
    private let client: APIClient
    
    public init(client: APIClient = APIClient.shared) {
        self.client = client
        
        // Configure the base URL if not already set
        if client.baseURL == nil {
            client.baseURL = URL(string: "http://127.0.0.1:8000")
        }
    }
    
    // MARK: - Endpoints
    
    public func health() async throws -> HealthResponse {
        let request = HealthRequest()
        return try await client.send(request)
    }
    
    public func chat(_ input: ChatIn) async throws -> ChatResult {
        let request = ChatRequest(input: input)
        let output = try await client.send(request)
        // Note: We can't access HTTP response headers with AFN's send() method
        // If you need the X-Obi-Source header, you'll need to modify the ChatOut model
        // to include it, or use a different approach
        return ChatResult(body: output, source: nil)
    }
    
    public func discoverCompetitors(_ input: BusinessIn) async throws -> CompetitorList {
        let request = CompetitorDiscoverRequest(input: input)
        return try await client.send(request)
    }
    
    public func deepDive(_ input: DeepDiveIn) async throws -> DeepDiveReport {
        let request = DeepDiveRequest(input: input)
        return try await client.send(request)
    }
    
    // MARK: - Helper
    
    private static func parseObiSource(from response: HTTPURLResponse) -> ObiSource? {
        let headers = response.allHeaderFields
        for (key, value) in headers {
            if String(describing: key).lowercased() == "x-obi-source",
               let raw = value as? String,
               let src = ObiSource(rawValue: raw.lowercased()) {
                return src
            }
        }
        return nil
    }
}