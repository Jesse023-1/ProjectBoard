//
//  AddTaskView.swift
//  ProjectBoard
//

import SwiftUI

struct AddTaskView: View {

    let onSave: (String, String, TaskStatus, Date?) -> Bool

    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var desc = ""
    @State private var status: TaskStatus = .active
    @State private var hasDueDate = false
    @State private var dueDate = Date()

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
            .navigationTitle("New Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if onSave(
                            name,
                            desc,
                            status,
                            hasDueDate ? dueDate : nil
                        ) {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}
