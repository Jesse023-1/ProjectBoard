//
//  Project.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import Foundation
import SwiftData

@Model
final class Project {
    @Attribute(.unique) var id: UUID
    var name: String
    var desc: String
    var status: ProjectStatus
    var createdAt: Date
    var dueDate: Date?
    @Relationship(
            deleteRule: .cascade,
            inverse: \Task.project
        )
    var tasks: [Task]

    init(
        id: UUID = UUID(),
        name: String,
        desc: String,
        status: ProjectStatus = .draft,
        createdAt: Date = Date(),
        dueDate: Date? = nil,
        tasks: [Task] = []
    ) {
        self.id = id
        self.name = name
        self.desc = desc
        self.status = status
        self.createdAt = createdAt
        self.dueDate = dueDate
        self.tasks = tasks
    }
}
