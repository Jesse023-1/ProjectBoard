//
//  ProjectViewModel.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import Foundation
import SwiftUI

@MainActor
@Observable
final class ProjectViewModel {

    private let repository: any ProjectRepository

    private(set) var projects: [Project] = []

    var searchText = "" {
        didSet {
            fetchProjects()
        }
    }

    var errorMessage: String?

    var isLoading = false

    init(repository: any ProjectRepository) {
        self.repository = repository
    }

    func fetchProjects() {
        isLoading = true
        defer { isLoading = false }

        do {
            projects = try repository.fetchProjects(
                query: searchText
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func addProject(
        name: String,
        desc: String,
        dueDate: Date?
    ) {
        do {
            try repository.addProject(
                name: name,
                desc: desc,
                status: .draft,
                dueDate: dueDate
            )

            fetchProjects()

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateProject(
        project: Project,
        name: String,
        desc: String,
        status: ProjectStatus,
        dueDate: Date?
    ) {
        do {
            try repository.updateProject(
                project: project,
                name: name,
                desc: desc,
                status: status,
                dueDate: dueDate
            )

            fetchProjects()

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteProject(_ project: Project) {
        do {
            try repository.delete(project)
            fetchProjects()

        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
}

