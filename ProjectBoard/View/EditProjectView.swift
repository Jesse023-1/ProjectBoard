//
//  UpdateProjectView.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//

import SwiftUI

struct EditProjectView: View {

    @Environment(\.dismiss) private var dismiss

    let project: Project
    let viewModel: ProjectViewModel

    @State private var name: String
    @State private var desc: String
    @State private var status: ProjectStatus

    @State private var hasDueDate: Bool
    @State private var dueDate: Date

    init(
        project: Project,
        viewModel: ProjectViewModel
    ) {
        self.project = project
        self.viewModel = viewModel

        _name = State(initialValue: project.name)
        _desc = State(initialValue: project.desc)
        _status = State(initialValue: project.status)

        _hasDueDate = State(
            initialValue: project.dueDate != nil
        )

        _dueDate = State(
            initialValue: project.dueDate ?? Date()
        )
    }

    var body: some View {
        NavigationStack {
            Form {

                Section("Project Information") {
                    TextField("Project Name", text: $name)

                    TextField(
                        "Description",
                        text: $desc,
                        axis: .vertical
                    )
                    .lineLimit(3...5)
                }

                Section("Status") {
                    Picker("Status", selection: $status) {
                        Text("Draft").tag(ProjectStatus.draft)
                        Text("Active").tag(ProjectStatus.active)
                        Text("On Hold").tag(ProjectStatus.onHold)
                        Text("Completed").tag(ProjectStatus.completed)
                    }
                }

                Section("Due Date") {
                    Toggle("Set due date", isOn: $hasDueDate)

                    if hasDueDate {
                        DatePicker(
                            "Due Date",
                            selection: $dueDate,
                            displayedComponents: .date
                        )
                    }
                }
            }
            .navigationTitle("Edit Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(
                        name.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                }
            }
        }
    }

    private func saveChanges() {
        viewModel.updateProject(
            project: project,
            name: name,
            desc: desc,
            status: status,
            dueDate: hasDueDate ? dueDate : nil
        )

        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}
