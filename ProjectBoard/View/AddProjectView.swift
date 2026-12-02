//
//  AddProjectView.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//

import SwiftUI

struct AddProjectView: View {

    @Environment(\.dismiss) private var dismiss

    let viewModel: ProjectViewModel

    @State private var name = ""
    @State private var desc = ""

    @State private var hasDueDate = false
    @State private var dueDate = Date()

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
                    HStack {
                        Text("Starting Status")
                        Spacer()
                        Text("Draft")
                            .foregroundStyle(.secondary)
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
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveProject()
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

    private func saveProject() {
        viewModel.addProject(
            name: name,
            desc: desc,
            dueDate: hasDueDate ? dueDate : nil
        )

        if viewModel.errorMessage == nil {
            dismiss()
        }
    }
}
