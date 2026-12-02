//
//  TaskViewModel.swift
//  ProjectBoard
//

import Foundation
import SwiftUI

@MainActor
@Observable
final class TaskViewModel {

    private let repository: any TaskRepository
    private let project: Project

    private(set) var tasks: [Task] = []
    var errorMessage: String?

    init(project: Project, repository: any TaskRepository) {
        self.project = project
        self.repository = repository
    }

    func fetchTasks() {
        do {
            tasks = try repository.fetchTasks(for: project, query: nil)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    @discardableResult
    func addTask(
        name: String,
        desc: String,
        status: TaskStatus,
        dueDate: Date?
    ) -> Bool {
        do {
            try repository.addTask(
                to: project,
                name: name,
                desc: desc,
                status: status,
                dueDate: dueDate
            )
            fetchTasks()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    @discardableResult
    func updateTask(
        task: Task,
        name: String,
        desc: String,
        status: TaskStatus,
        dueDate: Date?
    ) -> Bool {
        do {
            try repository.updateTask(
                task: task,
                name: name,
                desc: desc,
                status: status,
                dueDate: dueDate
            )
            fetchTasks()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func deleteTask(_ task: Task) {
        do {
            try repository.delete(task)
            fetchTasks()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func clearError() {
        errorMessage = nil
    }
}
