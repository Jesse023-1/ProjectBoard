//
//  ProjectStatus.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import Foundation

enum ProjectStatus: String, Codable, CaseIterable {
    case draft
    case active
    case onHold
    case completed
}
