//
//  ProjectRepository.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import Foundation
import SwiftData

@MainActor
protocol ProjectRepository {
    func fetchProjects(query: String?) throws -> [Project]

    func addProject(
        name: String,
        desc: String,
        status: ProjectStatus,
        dueDate: Date?
    ) throws

    func updateProject(
        project: Project,
        name: String,
        desc: String,
        status: ProjectStatus,
        dueDate: Date?
    ) throws

    func delete(_ project: Project) throws
}

@MainActor
final class SwiftDataProjectRepository: ProjectRepository {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        context.autosaveEnabled = false
    }

    func fetchProjects(query: String?) throws -> [Project] {

        let term = (query ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let descriptor: FetchDescriptor<Project>

        if !term.isEmpty {
            descriptor = FetchDescriptor(
                predicate: #Predicate<Project> { project in
                    project.name.localizedStandardContains(term)
                },
                sortBy: [
                    SortDescriptor(\.createdAt, order: .reverse)
                ]
            )
        } else {
            descriptor = FetchDescriptor(
                sortBy: [
                    SortDescriptor(\.createdAt, order: .reverse)
                ]
            )
        }

        return try context.fetch(descriptor)
    }

    func addProject(
        name: String,
        desc: String,
        status: ProjectStatus,
        dueDate: Date?
    ) throws {

        let validName = try validatedName(name)

        let project = Project(
            name: validName,
            desc: normalizedDescription(desc),
            status: .draft,
            dueDate: dueDate
        )

        context.insert(project)

        try saveChanges()
    }

    func updateProject(
        project: Project,
        name: String,
        desc: String,
        status: ProjectStatus,
        dueDate: Date?
    ) throws {

        let validName = try validatedName(name)

        project.name = validName
        project.desc = normalizedDescription(desc)
        project.status = status
        project.dueDate = dueDate

        try saveChanges()
    }

    func delete(_ project: Project) throws {

        context.delete(project)

        try saveChanges()
    }

    private func validatedName(_ title: String) throws -> String {

        let trimmed = title.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !trimmed.isEmpty else {
            throw ProjectInputError.emptyTitle
        }

        return trimmed
    }

    private func normalizedDescription(_ desc: String?) -> String {

        guard let text = desc?.trimmingCharacters(
            in: .whitespacesAndNewlines
        ), !text.isEmpty else {
            return ""
        }

        return text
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

private enum ProjectInputError: LocalizedError {

    case emptyTitle

    var errorDescription: String? {
        switch self {
        case .emptyTitle:
            return "Enter a name before saving."
        }
    }
}
