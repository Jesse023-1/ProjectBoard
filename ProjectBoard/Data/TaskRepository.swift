//
//  TaskRepository.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import Foundation
import SwiftData

@MainActor
protocol TaskRepository {

    func fetchTasks(
        for project: Project,
        query: String?
    ) throws -> [Task]

    func addTask(
        to project: Project,
        name: String,
        desc: String,
        status: TaskStatus,
        dueDate: Date?
    ) throws

    func updateTask(
        task: Task,
        name: String,
        desc: String,
        status: TaskStatus,
        dueDate: Date?
    ) throws

    func delete(_ task: Task) throws
}

@MainActor
final class SwiftDataTaskRepository: TaskRepository {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        context.autosaveEnabled = false
    }

    func fetchTasks(
        for project: Project,
        query: String?
    ) throws -> [Task] {

        let term = (query ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let projectID = project.id

        let descriptor: FetchDescriptor<Task>

        if !term.isEmpty {
            descriptor = FetchDescriptor(
                predicate: #Predicate<Task> { task in
                    task.project.id == projectID &&
                    task.name.localizedStandardContains(term)
                },
                sortBy: [
                    SortDescriptor(\.dueDate, order: .forward)
                ]
            )
        } else {
            descriptor = FetchDescriptor(
                predicate: #Predicate<Task> { task in
                    task.project.id == projectID
                },
                sortBy: [
                    SortDescriptor(\.dueDate, order: .forward)
                ]
            )
        }

        return try context.fetch(descriptor)
    }

    func addTask(
        to project: Project,
        name: String,
        desc: String,
        status: TaskStatus,
        dueDate: Date?
    ) throws {

        let validName = try validatedName(name)

        let task = Task(
            name: validName,
            desc: normalizedDescription(desc),
            status: status,
            dueDate: dueDate,
            project: project
        )

        context.insert(task)

        try saveChanges()
    }

    func updateTask(
        task: Task,
        name: String,
        desc: String,
        status: TaskStatus,
        dueDate: Date?
    ) throws {

        let validName = try validatedName(name)

        task.name = validName
        task.desc = normalizedDescription(desc)
        task.status = status
        task.dueDate = dueDate

        try saveChanges()
    }

    func delete(_ task: Task) throws {

        context.delete(task)

        try saveChanges()
    }

    private func validatedName(_ name: String) throws -> String {

        let trimmed = name.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmed.isEmpty else {
            throw TaskInputError.emptyName
        }

        return trimmed
    }

    private func normalizedDescription(_ desc: String) -> String {

        desc.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }

    private func saveChanges() throws {

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}

private enum TaskInputError: LocalizedError {

    case emptyName

    var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Enter a task name before saving."
        }
    }
}

