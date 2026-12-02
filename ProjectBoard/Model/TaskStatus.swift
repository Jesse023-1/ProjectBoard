//
//  TaskStatus.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import Foundation

enum TaskStatus: String, Codable, CaseIterable {
    case active
    case onHold
    case completed
}
