//
//  ProjectRowView.swift
//  ProjectBoard
//
//  Created by Jesse John Dizon on 2026-11-23.
//
import SwiftUI

struct ProjectRowView: View {

    let project: Project

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack {
                Text(project.name)
                    .font(.headline)

                Spacer()

                Text(project.status.rawValue.capitalized)
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(statusColor.opacity(0.15))
                    .foregroundStyle(statusColor)
                    .clipShape(Capsule())
            }

            if !project.desc.isEmpty {
                Text(project.desc)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label("Completion", systemImage: "checkmark.circle")

                    Spacer()

                    Text(completion, format: .percent)
                        .fontWeight(.medium)
                }

                ProgressView(value: completion)
                    .tint(.green)
                    .accessibilityLabel("Completion")
                    .accessibilityValue(Text(completion, format: .percent))
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            HStack {
                Label(
                    "\(project.tasks.count) Tasks",
                    systemImage: "checklist"
                )

                Spacer()

                if let dueDate = project.dueDate {
                    Label(
                        dueDate.formatted(date: .abbreviated, time: .omitted),
                        systemImage: "calendar"
                    )
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var completion: Double {
        guard !project.tasks.isEmpty else {
            return 0
        }

        let completedTaskCount = project.tasks.count {
            $0.status == .completed
        }

        return Double(completedTaskCount) / Double(project.tasks.count)
    }

    private var statusColor: Color {
        switch project.status {
        case .draft:
            return .gray
        case .active:
            return .blue
        case .onHold:
            return .orange
        case .completed:
            return .green
        }
    }
}
