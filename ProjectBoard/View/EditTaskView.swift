//
//  EditTaskView.swift
//  ProjectBoard
//

import SwiftUI

struct EditTaskView: View {

    @Environment(\.dismiss) private var dismiss

    let task: Task
    let viewModel: TaskViewModel

    @State private var name: String
    @State private var desc: String
    @State private var status: TaskStatus
    @State private var hasDueDate: Bool
    @State private var dueDate: Date

    init(task: Task, viewModel: TaskViewModel) {
        self.task = task
        self.viewModel = viewModel

        _name = State(initialValue: task.name)
        _desc = State(initialValue: task.desc)
        _status = State(initialValue: task.status)
        _hasDueDate = State(initialValue: task.dueDate != nil)
        _dueDate = State(initialValue: task.dueDate ?? Date())
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Task Details") {
                    TextField("Task name", text: $name)
                    TextField("Description", text: $desc, axis: .vertical)
                        .lineLimit(3...6)

                    Picker("Status", selection: $status) {
                        ForEach(TaskStatus.allCases, id: \.self) { status in
                            Text(status.rawValue.capitalized)
                                .tag(status)
                        }
                    }
                }

                Section("Due Date") {
                    Toggle("Set a due date", isOn: $hasDueDate)

                    if hasDueDate {
                        DatePicker(
                            "Due date",
                            selection: $dueDate,
                            displayedComponents: .date
                        )
                    }
                }
            }
            .navigationTitle("Edit Task")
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
        if viewModel.updateTask(
            task: task,
            name: name,
            desc: desc,
            status: status,
            dueDate: hasDueDate ? dueDate : nil
        ) {
            dismiss()
        }
    }
}
