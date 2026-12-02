//
//  ProjectDetailView.swift
//  ProjectBoard
//

import SwiftUI
import SwiftData

struct ProjectDetailView: View {

    @Environment(\.dismiss) private var dismiss

    let project: Project

    @State private var projectViewModel: ProjectViewModel
    @State private var viewModel: TaskViewModel
    @State private var showingAddTask = false
    @State private var showingEditProject = false
    @State private var showingDeleteProject = false
    @State private var selectedTask: Task?
    @State private var taskToDelete: Task?

    init(project: Project, context: ModelContext) {
        self.project = project

        _projectViewModel = State(
            initialValue: ProjectViewModel(
                repository: SwiftDataProjectRepository(context: context)
            )
        )
        _viewModel = State(
            initialValue: TaskViewModel(
                project: project,
                repository: SwiftDataTaskRepository(context: context)
            )
        )
    }

    var body: some View {
        let tasks = viewModel.tasks

        List {
            ProjectTaskHeader(
                description: project.desc,
                status: project.status,
                createdAt: project.createdAt,
                dueDate: project.dueDate
            )

            Section("Tasks") {
                if tasks.isEmpty {
                    ContentUnavailableView(
                        "No Tasks",
                        systemImage: "checklist",
                        description: Text("Add a task to get started.")
                    )
                } else {
                    ForEach(tasks) { task in
                        HStack(spacing: 8) {
                            Button {
                                selectedTask = task
                            } label: {
                                TaskRowView(task: task)
                            }
                            .buttonStyle(.plain)

                            Button {
                                selectedTask = task
                            } label: {
                                Image(systemName: "pencil")
                            }
                            .buttonStyle(.bordered)
                            .accessibilityLabel("Edit \(task.name)")

                            Button(role: .destructive) {
                                taskToDelete = task
                            } label: {
                                Image(systemName: "trash")
                            }
                            .buttonStyle(.bordered)
                            .accessibilityLabel("Delete \(task.name)")
                        }
                    }
                }
            }
        }
        .navigationTitle(project.name)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    showingAddTask = true
                } label: {
                    Label("Add Task", systemImage: "plus")
                }

                Button {
                    showingEditProject = true
                } label: {
                    Label("Edit Project", systemImage: "pencil")
                }

                Button(role: .destructive) {
                    showingDeleteProject = true
                } label: {
                    Label("Delete Project", systemImage: "trash")
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            AddTaskView { name, desc, status, dueDate in
                viewModel.addTask(
                    name: name,
                    desc: desc,
                    status: status,
                    dueDate: dueDate
                )
            }
        }
        .sheet(item: $selectedTask) { task in
            EditTaskView(task: task, viewModel: viewModel)
        }
        .sheet(isPresented: $showingEditProject) {
            EditProjectView(
                project: project,
                viewModel: projectViewModel
            )
        }
        .confirmationDialog(
            "Delete Project?",
            isPresented: $showingDeleteProject,
            titleVisibility: .visible
        ) {
            Button("Delete Project", role: .destructive) {
                projectViewModel.deleteProject(project)

                if projectViewModel.errorMessage == nil {
                    dismiss()
                }
            }
        } message: {
            Text("This will permanently delete the project and all of its tasks.")
        }
        .confirmationDialog(
            "Delete Task?",
            isPresented: Binding(
                get: { taskToDelete != nil },
                set: { if !$0 { taskToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Task", role: .destructive) {
                if let taskToDelete {
                    viewModel.deleteTask(taskToDelete)
                }
                self.taskToDelete = nil
            }
        } message: {
            Text("This task will be permanently deleted.")
        }
        .alert(
            "Error",
            isPresented: Binding(
                get: { projectViewModel.errorMessage != nil },
                set: { if !$0 { projectViewModel.clearError() } }
            )
        ) {
            Button("OK") {
                projectViewModel.clearError()
            }
        } message: {
            Text(projectViewModel.errorMessage ?? "")
        }
        .alert(
            "Error",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.clearError() } }
            )
        ) {
            Button("OK") {
                viewModel.clearError()
            }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onAppear {
            viewModel.fetchTasks()
        }
    }
}

private struct ProjectTaskHeader: View {

    let description: String
    let status: ProjectStatus
    let createdAt: Date
    let dueDate: Date?

    var body: some View {
        Section {
            if !description.isEmpty {
                Text(description)
            }

            LabeledContent("Status") {
                Text(status.rawValue.capitalized)
            }

            LabeledContent("Created") {
                Text(createdAt, format: .dateTime.month().day().year())
            }

            if let dueDate {
                LabeledContent("Due Date") {
                    Text(dueDate, format: .dateTime.month().day().year())
                }
            }
        }
    }
}

private struct TaskRowView: View {

    let task: Task

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: statusImage)
                .foregroundStyle(statusColor)

            VStack(alignment: .leading, spacing: 4) {
                Text(task.name)

                if !task.desc.isEmpty {
                    Text(task.desc)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            Spacer()

            if let dueDate = task.dueDate {
                Text(dueDate, format: .dateTime.month().day())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var statusImage: String {
        switch task.status {
        case .active:
            return "circle"
        case .onHold:
            return "pause.circle"
        case .completed:
            return "checkmark.circle.fill"
        }
    }

    private var statusColor: Color {
        switch task.status {
        case .active:
            return .blue
        case .onHold:
            return .orange
        case .completed:
            return .green
        }
    }
}
