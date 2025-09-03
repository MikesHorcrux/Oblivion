//
//  ObiSource.swift
//  Oblivion
//
//  Created by Mike  Van Amburg on 9/3/25.
//

import Foundation

public enum ObiSource: String, Codable {
    case openai
    case fallback
    case degraded
}
