//
//  ChatModels.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation

public struct ChatIn: Codable, Equatable {
    public let messages: [ChatMessage]
    public let sessionId: String?
    public let temperature: Double?

    public init(messages: [ChatMessage], sessionId: String? = nil, temperature: Double? = nil) {
        self.messages = messages
        self.sessionId = sessionId
        self.temperature = temperature
    }
    
    enum CodingKeys: String, CodingKey {
        case messages
        case sessionId = "session_id"
        case temperature
    }
}

public struct ChatOut: Codable, Equatable {
    public let reply: String
}

public struct ChatResult: Equatable {
    public let body: ChatOut
    public let source: ObiSource?
}
