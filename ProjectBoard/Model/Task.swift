//
//  Task.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import Foundation
import SwiftData

@Model
final class Task {
    @Attribute(.unique) var id: UUID
    var name: String
    var desc: String
    var status: TaskStatus
    var dueDate: Date?
    
    var project: Project
    
    init(id: UUID = UUID(), name: String, desc: String, status: TaskStatus, dueDate: Date? = nil, project: Project) {
        self.id = id
        self.name = name
        self.desc = desc
        self.status = status
        self.dueDate = dueDate
        self.project = project
    }
}
