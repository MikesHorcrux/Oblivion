//
//  TestAPIView.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import SwiftUI
import AnotherFuckingNetworkingSDK

struct TestAPIView: View {
    @State private var apiService = OblivionAPIService()
    @State private var jsonResponse: String = "No request made yet"
    @State private var isLoading = false
    @State private var lastError: String?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack {
                        Text("🔥 Oblivion API Test 🔥")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Base URL: http://127.0.0.1:8000")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    
                    // Test Buttons
                    VStack(spacing: 12) {
                        Button(action: testHealth) {
                            HStack {
                                Image(systemName: "heart.fill")
                                Text("Test Health Check")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                        
                        Button(action: testChat) {
                            HStack {
                                Image(systemName: "message.fill")
                                Text("Test Chat")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                        
                        Button(action: testCompetitors) {
                            HStack {
                                Image(systemName: "magnifyingglass")
                                Text("Test Competitor Discovery")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                        
                        Button(action: testDeepDive) {
                            HStack {
                                Image(systemName: "doc.text.magnifyingglass")
                                Text("Test Deep Dive")
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.purple)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                    }
                    .disabled(isLoading)
                    .padding(.horizontal)
                    
                    // Loading indicator
                    if isLoading {
                        HStack {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Making API call...")
                                .font(.caption)
                        }
                        .padding()
                    }
                    
                    // Error display
                    if let error = lastError {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .foregroundColor(.red)
                                Text("Error")
                                    .font(.headline)
                                    .foregroundColor(.red)
                            }
                            
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(8)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(4)
                        }
                        .padding()
                    }
                    
                    // JSON Response Display
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: "doc.text")
                            Text("JSON Response")
                                .font(.headline)
                        }
                        
                        ScrollView {
                            Text(jsonResponse)
                                .font(.system(.caption, design: .monospaced))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                        .frame(minHeight: 200, maxHeight: 400)
                    }
                    .padding()
                }
            }
            .navigationTitle("API Test")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - Test Functions
    
    private func testHealth() {
        makeRequest("Health Check") {
            let response = try await apiService.health()
            return try encodeToJSON(response)
        }
    }
    
    private func testChat() {
        let input = ChatIn(
            messages: [
                ChatMessage(role: .user, content: "We're launching a fintech app in the EU. What should our first 90-day plan include?")
            ],
            temperature: 0.3
        )
        
        makeRequest("Chat") {
            let result = try await apiService.chat(input)
            let responseDict: [String: Any] = [
                "reply": result.body.reply,
                "source": result.source?.rawValue ?? "unknown"
            ]
            return try JSONSerialization.data(withJSONObject: responseDict, options: .prettyPrinted)
        }
    }
    
    private func testCompetitors() {
        let input = BusinessIn(
            businessName: "MyFintech",
            website: "myfintech.com",
            category: "fintech",
            region: "EU",
            limit: 5
        )
        
        makeRequest("Competitor Discovery") {
            let response = try await apiService.discoverCompetitors(input)
            return try encodeToJSON(response)
        }
    }
    
    private func testDeepDive() {
        let input = DeepDiveIn(
            domain: "stripe.com",
            businessContext: "Payment processing competitor analysis",
            depth: .standard,
            limitNews: 5,
            style: .consultant
        )
        
        makeRequest("Deep Dive") {
            let response = try await apiService.deepDive(input)
            return try encodeToJSON(response)
        }
    }
    
    // MARK: - Helper Functions
    
    private func makeRequest(_ name: String, request: @escaping () async throws -> Data) {
        isLoading = true
        lastError = nil
        jsonResponse = "Loading \(name)..."
        
        Task {
            do {
                let data = try await request()
                await MainActor.run {
                    jsonResponse = String(data: data, encoding: .utf8) ?? "Invalid UTF-8 data"
                    isLoading = false
                }
            } catch let error as NetworkError {
                await MainActor.run {
                    handleNetworkError(error, requestName: name)
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    lastError = "Unknown error: \(error.localizedDescription)"
                    jsonResponse = "Request failed"
                    isLoading = false
                }
            }
        }
    }
    
    private func handleNetworkError(_ error: NetworkError, requestName: String) {
        switch error {
        case .invalidURL:
            lastError = "Invalid URL for \(requestName)"
            jsonResponse = "❌ Invalid URL"
            
        case .requestFailed(let statusCode, let data):
            lastError = "HTTP \(statusCode) for \(requestName)"
            if let data = data, let errorString = String(data: data, encoding: .utf8) {
                jsonResponse = "❌ HTTP \(statusCode)\n\n\(errorString)"
            } else {
                jsonResponse = "❌ HTTP \(statusCode) - No response body"
            }
            
        case .decodingFailed(let decodingError):
            lastError = "Decoding failed for \(requestName): \(decodingError.localizedDescription)"
            jsonResponse = "❌ JSON Decoding Error\n\n\(decodingError.localizedDescription)"
            
        case .unknown(let underlyingError):
            lastError = "Unknown error for \(requestName): \(underlyingError.localizedDescription)"
            jsonResponse = "❌ Unknown Error\n\n\(underlyingError.localizedDescription)"
        }
    }
    
    private func encodeToJSON<T: Encodable>(_ object: T) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return try encoder.encode(object)
    }
}

#Preview {
    TestAPIView()
}
